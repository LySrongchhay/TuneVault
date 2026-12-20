# TuneVault Architecture Review & Restructuring Guide

> **Branch:** `restructure` (created from `afcbbb5`, leaving `main` untouched)
> **Scope:** Analysis of current code, best-practice gaps, and exact adjustments to get songs flowing from **Models → Services → UI** **without JSON**.

---

## 1. Executive Summary

Your project already has a **good domain foundation**:
- Clean folder separation: `lib/model/`, `lib/service/`, and `lib/ui/` (`screens/`, `widget/`, `theme/`).
- Pure Dart services with unit tests (`test/library_service_test.dart`, `test/player_service_test.dart`, `test/playlist_service_test.dart`, `test/history_service_test.dart`, `test/discover_service_test.dart`).
- Good encapsulation in services (returning copies or unmodifiable lists instead of exposing private mutable lists directly).

**The core problem:** your `model/` and `service/` layers are **completely disconnected** from your `ui/` layer. Not a single file in `lib/ui/` imports any model or service.

```text
CURRENT STATE

  lib/model/  ──►  lib/service/  (tested, works in isolation, NOT used by UI)
                        ✕  (no connection, no shared instance, no seed data)
  lib/ui/     ──►  hardcoded strings, private AudioPlayer(), placeholder screens
```

Because of that gap, the app can only play one hardcoded file inside `MusicPlayer`, and the mini player, library list, playlists, and discover screens cannot share data or react to playback changes.

---

## 2. Detailed Problem Analysis

Below is every major issue found in the current codebase: **what it is**, **why it causes problems**, **the best approach to solve it**, and **why it matters**.

---

### Problem 1: No shared service instances & no way for UI to react to changes

- **Where it happens:**
  - `lib/ui/screens/home_shell.dart` creates no services and passes no data/callbacks down.
  - `lib/service/library_service.dart`, `player_service.dart`, `playlist_service.dart`, `history_service.dart`, and `discover_service.dart` are plain Dart classes with no change notifications (`ChangeNotifier`, `ValueNotifier`, or `Stream`).
- **Why it causes problems:**
  - If `Library` creates its own `LibraryService()` and `MiniMusicPlayer` creates its own `PlayerService()`, each widget gets a **separate copy of the data**—tapping a song in Library will never update MiniMusicPlayer.
  - Even if you share the same instance, plain Dart methods (`addTrack()`, `play()`, `next()`) do **not** tell Flutter to rebuild the UI. The screen stays frozen on old data.
- **Best approach to solve it:**
  - Create **one instance** of each service at the top of the app (in `HomeShell` state or an app-level widget in `main.dart`).
  - Wrap state updates in Flutter's built-in `ChangeNotifier` (no extra package required) and rebuild affected widgets with `ListenableBuilder`.
  - Pass services (or controllers) into screens/widgets via constructor parameters now. (You can adopt `provider` or `riverpod` later if prop passing grows too large.)
- **Why it matters:**
  - Guarantees a **single source of truth**: Library, Playlist, Discover, MiniMusicPlayer, and the full MusicPlayer always show the exact same tracks, queue, and playback state.

---

### Problem 2: `AudioPlayer` lives inside a UI widget (`MusicPlayer`)

- **Where it happens:** `lib/ui/widget/music_player.dart` (lines 14–69)
  - Creates a private `final AudioPlayer player = AudioPlayer();` inside `_MusicPlayerState`.
  - Hardcodes `musicPath = "lib/asset/yt2mp3-batch-9ffc357d/echo_of_you.mp3"` and `Text("Mann Doss - Echo of You")`.
  - Never calls `player.dispose()` and never cancels its 3 stream subscriptions (`positionStream`, `durationStream`, `playerStateStream`).
- **Why it causes problems:**
  - Switching tabs or navigating away destroys and recreates the widget, stopping or duplicating audio playback.
  - `MiniMusicPlayer` and `MusicPlayer` cannot control the same audio stream—you would end up playing two songs at once if both had players.
  - Missing `dispose()` and uncanceled listeners cause **memory leaks** and `setState() called after dispose()` crashes.
  - `handlePause()` (lines 25–31) does not trigger `setState`, so the play/pause icon can show the wrong state until another stream event triggers a rebuild.
  - `Slider` (lines 77–82) passes `position.inSeconds.toDouble()` with `max: duration.inSeconds.toDouble()` without clamping. During track loading/seeking, `position` can briefly exceed `duration` (or `duration` can be `0`), causing a Flutter range assertion crash.
- **Best approach to solve it:**
  - Move `AudioPlayer` **out of the UI completely** into a dedicated `PlaybackController` (extending `ChangeNotifier`) that lives at the app/shell level and owns:
    - One `AudioPlayer` (`just_audio`)
    - Your existing `PlayerService` (queue, shuffle, repeat logic)
    - Your `HistoryService` (logging plays)
    - All 3 stream subscriptions (canceled properly in `dispose()`, along with `player.dispose()`)
  - Make `MusicPlayer` and `MiniMusicPlayer` pure UI views that read state from `PlaybackController` and call methods like `togglePlayPause()`, `next()`, `previous()`, and `seek()`.
  - Clamp slider values: `value: position.inSeconds.toDouble().clamp(0.0, maxSeconds)`.
- **Why it matters:**
  - Playback survives tab switches and modal open/close smoothly.
  - Zero duplicate players, zero leaks, and reliable play/pause/seek UI.
  - **Crucial for your tests:** keeping `just_audio` out of `PlayerService` itself ensures your existing pure-Dart unit tests in `test/player_service_test.dart` keep passing without needing a device or mock platform channels.

---

### Problem 3: No catalog / seed data in `LibraryService` (and no `coverAsset` on `Track`)

- **Where it happens:**
  - `lib/service/library_service.dart` initializes `final List<Track> _tracks = [];` and nothing ever calls `loadTracks(...)` at app startup.
  - `lib/model/track.dart` has `audioAsset` and `localFilePath`, but **no `coverAsset` field** (unlike `Album` and `Playlist`, which both have `coverAsset`).
  - Meanwhile, `lib/asset/yt2mp3-batch-9ffc357d/covers/` contains **50 per-track `.jpg` cover files**, and `lib/asset/yt2mp3-batch-9ffc357d/` contains **51 `.mp3` files** (`echo_of_you.mp3` duplicates `Mann Doss - Echo of you (Audio).mp3`).
- **Why it causes problems:**
  - At launch, `libraryService.tracks` is always empty, so the UI has no songs to display.
  - Even after adding tracks, `SongTile`, `MiniMusicPlayer`, and `MusicPlayer` have no way to know which cover image belongs to a `Track` without hardcoding paths in the UI.
- **Best approach to solve it (NO JSON required):**
  - Add `final String? coverAsset;` to `Track` in `lib/model/track.dart`.
  - Add a seed method in `LibraryService` (e.g., `loadDefaultTracks()`) or a dedicated Dart catalog file imported only by `LibraryService` that creates `Track(...)` objects directly from your model:
    ```dart
    // Inside LibraryService (or a helper called by it)
    void loadDefaultTracks() {
      loadTracks([
        Track(
          id: 'track-1',
          title: 'Echo of You',
          artistName: 'Mann Doss',
          genre: 'Pop',
          durationSec: 217,
          audioAsset: 'lib/asset/yt2mp3-batch-9ffc357d/Mann Doss - Echo of you (Audio).mp3',
          coverAsset: 'lib/asset/yt2mp3-batch-9ffc357d/covers/Mann Doss - Echo of you (Audio).jpg',
        ),
        // Add 3–5 tracks first to verify end-to-end, then the rest
      ]);
    }
    ```
  - Make every `audioAsset` and `coverAsset` string match the exact path relative to the project root as declared in `pubspec.yaml`.
  - Skip `echo_of_you.mp3` if you already include `Mann Doss - Echo of you (Audio).mp3`.
  - *Note:* `manifest.json` does not need to be parsed or used at all. You can simply leave it unused (or remove it from bundled assets later).
- **Why it matters:**
  - Gives you **type-safe, compile-time checked** track data with zero JSON parsing boilerplate.
  - Every UI screen automatically receives accurate titles, artists, genres, audio paths, and cover images straight from `LibraryService`.
  - If you ever switch to SQLite, local file scanning, or an API later, you only change how `LibraryService` loads `_tracks`—your UI doesn't change at all.

---

### Problem 4: Placeholder / miswired UI screens and widgets

- **Where it happens:**
  - `lib/ui/screens/library.dart` returns `MusicPlayer()` instead of a scrollable list of songs.
  - `lib/ui/widget/music_tile.dart` (`SongTile`) is a stub with `Image.asset('')` (calling this throws an asset load error).
  - `lib/ui/widget/mini_music_player.dart` hardcodes one cover, `"Song"`, `"ArtistName"`, and uses plain `Icon` widgets instead of `IconButton`.
  - `lib/ui/screens/playlist.dart` and `lib/ui/screens/discover.dart` only return centered `Text(...)`.
  - `lib/ui/screens/home_shell.dart`:
    - Uses `switch (currentTab)` (lines 30–34), which **disposes and resets** the inactive screen every time you switch tabs (losing scroll position and search text).
    - Places `MiniMusicPlayer` in a `Stack` at `bottom: 8` (line 35). Once `LibraryScreen` has a `ListView`, the bottom song tile will be **covered behind** the mini player unless you add bottom padding or place the mini player inside a `Column` above the navbar.
- **Why it causes problems:**
  - Users can't browse songs, pick a track, use controls in the mini player, or see playlists/history.
  - Even with services wired up, `Stack` overlay without padding hides content, and `switch` resets tab UX.
- **Best approach to solve it:**
  - Replace `switch (currentTab)` in `HomeShell` with `IndexedStack` (preserves scroll/search state across tabs).
  - Lay out the body as a `Column` (`Expanded(child: IndexedStack(...))` + `MiniMusicPlayer(...)`) so the mini player **never** covers the last song in a list.
  - Hide `MiniMusicPlayer` when `currentTrack == null` (or show an idle state).
  - Build `SongTile` as a clean reusable `StatelessWidget` accepting `Track track`, `bool isActive`, and `VoidCallback onTap`, with a fallback music icon when `track.coverAsset == null` (or fails to load via `errorBuilder`).
  - Tap on `MiniMusicPlayer` opens the full `MusicPlayer` inside `showModalBottomSheet` (with `isScrollControlled: true`) or `Navigator.push`.
- **Why it matters:**
  - Matches how real music apps work (persistent mini player above bottom nav, tappable full player, smooth tab switching with preserved scroll).

---

### Problem 5: Class name collision (`Playlist`)

- **Where it happens:**
  - Model: `lib/model/playlist.dart` → `class Playlist`
  - Screen: `lib/ui/screens/playlist.dart` → `class Playlist`
- **Why it causes problems:**
  - Any file that needs both the playlist screen and the `Playlist` model (like `HomeShell` or playlist details) gets an **ambiguous import error**, forcing awkward `import ... as model;` aliases everywhere.
- **Best approach to solve it:**
  - Rename screen classes consistently:
    - `Library` → `LibraryScreen`
    - `Playlist` → `PlaylistScreen`
    - `Discover` → `DiscoverScreen`
- **Why it matters:**
  - Eliminates import conflicts and makes it immediately obvious when reading code whether a class is a UI screen or a data model.

---

### Problem 6: Logic, hygiene & build issues found

| Location | Issue | Why it causes problems | Fix |
|---|---|---|---|
| `lib/service/discover_service.dart` (lines 33–50) | Creates a fresh `PlaylistService()` inside `generateDiscoverMix()` and loops over all tracks even when `favoriteGenre == null` | Minor inconsistency; wastes work when history is empty | Return `mix` early when `recent.isEmpty` / `favoriteGenre == null`; reuse or make `addTrack` clear as a utility |
| `lib/service/player_service.dart` (line 48) | Uses `queue.length - 1` (getter that copies the list) instead of `_queue.length - 1` | Unnecessary list copy during `loadQueue` | Change `queue.length - 1` → `_queue.length - 1` |
| `lib/ui/widget/bottom_navbar.dart` (line 43) | Typo `"Dsicover"` and hardcoded labels/icons repeating `NavTabs` enum | Visible UI typo; updating a tab requires editing 2 places | Map directly over `NavTabs.values` (fixes typo automatically) |
| `lib/main.dart` (lines 1, 4) | Unnecessary `cupertino.dart` and unused `bottom_navbar.dart` imports | Fails clean `flutter analyze` | Remove both unused imports |
| `test/widget_test.dart` (line 16) | References `const MyApp()` which does not exist | **Compile error in `flutter analyze`** and failing widget test | Update test to pump `HomeShell` or create a root `TuneVaultApp` widget |
| `analysis_options.yaml` (lines 26–28) | Stray `asset:` block at bottom | Belongs in `pubspec.yaml`, not analyzer config; confusing/invalid config | Remove lines 26–28 from `analysis_options.yaml` |
| `lib/asset/` folder layout | Assets stored inside `lib/` (non-standard) | Works while listed in `pubspec.yaml`, but mixes source code with media assets | Optional: move to top-level `assets/audio/` and `assets/covers/`, update `pubspec.yaml` |
| `lib/tune_vault.dart` & `bin/tune_vault.dart` | Leftover Dart CLI template files | Dead code unrelated to the Flutter app | Safe to remove when cleaning up |
| `.gitignore` & Git tracking | `lib/asset/` is **268.17 MB**; `android/.kotlin/` contains a temp error log | Committing large MP3s can break GitHub push limits; logs pollute git history | Add `android/.kotlin/` to `.gitignore`, and decide whether `lib/asset/` should be git-ignored |

> **Current `flutter analyze` status (3 issues):**
> 1. `info`: unnecessary `cupertino.dart` import (`lib/main.dart:1`)
> 2. `warning`: unused `bottom_navbar.dart` import (`lib/main.dart:4`)
> 3. `error`: `MyApp` isn't a class (`test/widget_test.dart:16`)

---

## 3. Target Architecture (No JSON, Service-Driven)

```text
                        ┌──────────────────────┐
                        │    lib/model/        │
                        │  Track (+coverAsset) │
                        │  Album, Artist       │
                        │  Playlist, Entry     │
                        │  PlayLog             │
                        └──────────┬───────────┘
                                   │ creates & manages
                                   ▼
 ┌─────────────────────────────────────────────────────────────────┐
 │                    lib/service/ (Pure Dart)                     │
 │                                                                 │
 │  LibraryService     ── seeds List<Track> in Dart, search/import │
 │  PlaylistService    ── manages List<Playlist>, add/remove/move  │
 │  HistoryService     ── logs PlayLog events                      │
 │  DiscoverService    ── reads HistoryService + LibraryService    │
 │  PlayerService      ── pure queue/shuffle/repeat state machine  │
 │                        (existing unit tests stay 100% green!)   │
 └─────────────────────────────────┬───────────────────────────────┘
                                   │ bridged by
                                   ▼
 ┌─────────────────────────────────────────────────────────────────┐
 │      PlaybackController (ChangeNotifier)  — owns AudioPlayer    │
 │  • Single just_audio AudioPlayer + stream subscriptions         │
 │  • Syncs queue/play/pause/next/previous with PlayerService      │
 │  • Logs plays to HistoryService                                 │
 │  • Exposes: currentTrack, isPlaying, position, duration, etc.   │
 │  • Properly cancels listeners & disposes AudioPlayer            │
 └─────────────────────────────────┬───────────────────────────────┘
                                   │ created once & listened to via
                                   │ ListenableBuilder
                                   ▼
 ┌─────────────────────────────────────────────────────────────────┐
 │                     lib/ui/ (Thin Views)                        │
 │                                                                 │
 │  HomeShell       ── owns all services & PlaybackController      │
 │    ├─ LibraryScreen   ── ListView.builder of SongTile           │
 │    ├─ PlaylistScreen  ── list/detail backed by PlaylistService  │
 │    ├─ DiscoverScreen  ── recent + mix from DiscoverService      │
 │    ├─ MiniMusicPlayer ── sits cleanly above BottomNavbar        │
 │    └─ MusicPlayer     ── modal sheet/page using same controller │
 └─────────────────────────────────────────────────────────────────┘
```

**Why this design is the best fit for your project:**
- Matches your exact rule: **no JSON, songs created directly from `Track` in `LibraryService`, everything flows through services**.
- Preserves **all existing unit tests** unchanged.
- Keeps UI widgets simple and declarative—widgets only display data and forward taps.
- Zero extra third-party packages required (uses Flutter's built-in `ChangeNotifier` + `ListenableBuilder`).
- Scales cleanly if you later add persistence (SharedPreferences / SQLite), real file importing (`file_picker`), or state management (`provider`).

---

## 4. Exact Step-by-Step Adjustment Plan

Follow this order so you can verify progress at each step without breaking the app:

### Step 1 — Extend `Track` model
- File: `lib/model/track.dart`
- Add `final String? coverAsset;` to `Track` and its constructor.

### Step 2 — Seed songs directly in `LibraryService`
- File: `lib/service/library_service.dart`
- Add `void loadDefaultTracks()` that populates `_tracks` using `loadTracks([ Track(...), ... ])`.
- Start with **3–5 real tracks** matching exact paths in `lib/asset/yt2mp3-batch-9ffc357d/` and `covers/`.
- Skip the duplicate `echo_of_you.mp3`.
- Optional: make `LibraryService` extend `ChangeNotifier` (call `notifyListeners()` in `addTrack` and `loadTracks`) if you plan to add/import tracks dynamically from the UI.

### Step 3 — Keep `PlayerService` pure & add `PlaybackController`
- File: `lib/service/player_service.dart`
  - Keep it pure Dart so `test/player_service_test.dart` still passes.
  - Fix line 48: `_queue.length - 1`.
- New file: `lib/service/playback_controller.dart` (extends `ChangeNotifier`)
  - Holds `final PlayerService playerService`, `final HistoryService historyService`, and `final AudioPlayer _audioPlayer = AudioPlayer()`.
  - Subscribes to `positionStream`, `durationStream`, and `playerStateStream` (save `StreamSubscription`s so you can cancel them in `dispose()`).
  - Key methods:
    - `Future<void> playQueue(List<Track> tracks, {int startIndex = 0})`
    - `Future<void> togglePlayPause()`
    - `Future<void> next()` / `Future<void> previous()`
    - `Future<void> seek(Duration position)`
    - `void toggleShuffle()` / `void cycleRepeatMode()`
  - When a track changes (or completes), load the asset via `_audioPlayer.setAsset(track.audioAsset!)` (or `setFilePath` when `track.isImported`), log it in `historyService`, and call `notifyListeners()`.
  - When `ProcessingState.completed` fires, automatically call `next()`.

### Step 4 — Rename colliding screen classes
- `lib/ui/screens/library.dart` → `LibraryScreen`
- `lib/ui/screens/playlist.dart` → `PlaylistScreen`
- `lib/ui/screens/discover.dart` → `DiscoverScreen`

### Step 5 — Wire everything once in `HomeShell`
- File: `lib/ui/screens/home_shell.dart`
- In `_HomeShellState`:
  - Create `LibraryService`, `PlaylistService`, `HistoryService`, `DiscoverService`, `PlayerService`, and `PlaybackController` once.
  - In `initState()`: call `libraryService.loadDefaultTracks()`.
  - In `dispose()`: call `playbackController.dispose()`.
- Replace `body: Stack(...)` with:
  ```dart
  body: Column(
    children: [
      Expanded(
        child: IndexedStack(
          index: currentTab.index,
          children: [
            LibraryScreen(library: libraryService, playback: playbackController),
            PlaylistScreen(playlists: playlistService, playback: playbackController),
            DiscoverScreen(discover: discoverService, playback: playbackController),
          ],
        ),
      ),
      MiniMusicPlayer(playback: playbackController),
    ],
  ),
  ```

### Step 6 — Connect UI widgets to services
1. **`SongTile` (`lib/ui/widget/music_tile.dart`)**
   - Parameters: `Track track`, `bool isActive`, `VoidCallback onTap`.
   - Show cover image (`Image.asset(track.coverAsset!)`) with a fallback icon if `null` or missing.
   - Show `track.title` and `track.artistName ?? 'Unknown Artist'`.
   - Highlight tile slightly when `isActive == true`.
2. **`LibraryScreen` (`lib/ui/screens/library.dart`)**
   - Replace `return MusicPlayer();` with a `ListView.builder` over `library.tracks`.
   - Optional search bar calling `library.searchTracks(query)`.
   - On tile tap: `playback.playQueue(visibleTracks, startIndex: index)`.
3. **`MiniMusicPlayer` (`lib/ui/widget/mini_music_player.dart`)**
   - Wrap in `ListenableBuilder(listenable: playback, ...)`.
   - If `playback.currentTrack == null`, return `const SizedBox.shrink()`.
   - Bind cover, title, artist to `playback.currentTrack`.
   - Use `IconButton` for previous, play/pause, and next.
   - Tapping the tile opens `MusicPlayer(playback: playback)` via `showModalBottomSheet`.
4. **`MusicPlayer` (`lib/ui/widget/music_player.dart`)**
   - Remove its private `AudioPlayer()`, hardcoded path/title, and stream listeners.
   - Wrap in `ListenableBuilder(listenable: playback, ...)`.
   - Clamp slider: `max = duration.inSeconds.toDouble()`, `value = position.inSeconds.toDouble().clamp(0.0, max)`.
5. **`PlaylistScreen` & `DiscoverScreen`**
   - Wire to `PlaylistService` and `DiscoverService` once Library + playback work end-to-end.

### Step 7 — Clean up analyzer & repo hygiene
- Remove stray `asset:` block from `analysis_options.yaml`.
- Fix `"Dsicover"` typo (and loop over `NavTabs.values`) in `lib/ui/widget/bottom_navbar.dart`.
- Remove unused imports in `lib/main.dart`.
- Update `test/widget_test.dart` so `flutter analyze` and `flutter test` pass with 0 errors.
- Add `android/.kotlin/` to `.gitignore` (and decide whether to git-ignore `lib/asset/`).

---

## 5. Verification Checklist (When Restructuring Is Done)

- [ ] `flutter analyze` returns **0 issues**.
- [ ] All existing unit tests pass (`flutter test` — including `player_service_test.dart`).
- [ ] Library lists tracks seeded in `LibraryService` with covers, titles, and artists.
- [ ] Tapping a song starts real audio playback and shows the active track in `MiniMusicPlayer`.
- [ ] Switching between Library / Playlist / Discover does **not** interrupt playback or reset scroll position.
- [ ] Opening the full `MusicPlayer` controls the **exact same** playing track (play/pause, seek, next, previous).
- [ ] `MiniMusicPlayer` never covers the last song in `LibraryScreen`.
- [ ] Playing tracks logs entries into `HistoryService`, populating `DiscoverScreen`.
