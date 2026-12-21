# TuneVault — Beginner-Friendly Task Division & Guide (Hab & Chhay)

**Branch:** `feat/app-implementation` (created from `main` at `afcbbb5`)  
**Goal:** Build on top of `main` to achieve the same code structure and features as the `restructure` branch.

---

## Quick Dart Cheat Sheet (For Beginners)

You will see these keywords everywhere in the code below:
- `final` — a variable you set **once** and can't reassign later.
- `const` — a value known before the app runs (saves memory in Flutter).
- `late final` — "I promise I will set this variable once before I use it" (usually inside `initState()`).
- `String?` — the `?` means the value is allowed to be `null` (empty/missing).
- `a ?? b` — "use `a`, or if `a` is `null`, use `b` instead."
- `required` — whoever creates this class **must** pass this parameter.
- `async` / `await` — used for slow tasks (like loading an MP3 file) so the screen doesn't freeze.
- `ChangeNotifier` — a class that can shout *"Hey UI, my data changed!"* by calling `notifyListeners()`.
- `ListenableBuilder` — a Flutter widget that automatically rebuilds whenever a `ChangeNotifier` (or `ValueNotifier`) changes.

---

## Do We Need Starter Code?

**No.** `main` already has the starter foundation:
- Models in `lib/model/` (`Track`, `Artist`, `Album`, `Playlist`, `PlaylistEntry`, `PlayLog`)
- Services in `lib/service/` (`LibraryService`, `PlaylistService`, `HistoryService`, `DiscoverService`, `PlayerService`)
- Existing tests in `test/`
- Theme (`lib/ui/theme/app_color.dart`), `BottomNavbar`, and screen skeletons

Both of you only need to agree on the **Shared Contract** below so you can work in parallel with zero merge conflicts.

---

## Shared Contract (Agree Before Coding)

| Component | File | What both sides rely on |
| :--- | :--- | :--- |
| `Track` | `lib/model/track.dart` | Has `final String? coverAsset;` |
| `PlaybackController` | `lib/service/playback_controller.dart` | `extends ChangeNotifier` with getters: `currentTrack`, `queue`, `isPlaying`, `isShuffled`, `repeatMode`, `position`, `duration`, `errorMessage`, and methods: `playPlaylist`, `playQueue`, `togglePlayPause`, `seek`, `next`, `previous`, `toggleShuffle`, `cycleRepeatMode` |
| `SongTile` | `lib/ui/widget/music_tile.dart` | `SongTile({required Track track, required VoidCallback onTap, bool isActive = false, Widget? trailing})` |
| Playlist refresh | `lib/ui/screens/home_shell.dart` | `ValueNotifier<int> playlistsRevision = ValueNotifier<int>(0);` + `VoidCallback onPlaylistsChanged` |

---

## Phase 0 — Shared Setup (Do First Together)

### `pubspec.yaml`
Add the audio packages under `dependencies`, and tell Flutter where the MP3 and cover folders are:

```yaml
dependencies:
  flutter:
    sdk: flutter
  just_audio: ^0.10.6     # Plays MP3 audio files
  path: ^1.9.0            # Helps join file paths safely
  path_provider: ^2.1.6   # Finds the phone's temporary folder

flutter:
  uses-material-design: true
  assets:
    - lib/asset/yt2mp3-batch-9ffc357d/
    - lib/asset/yt2mp3-batch-9ffc357d/covers/
```

Run in terminal:
```bash
flutter pub get
```

Make sure the MP3 files and `covers/` JPG files exist in `lib/asset/yt2mp3-batch-9ffc357d/`.

---

## Phase 1A — Hab (Data Loading, Audio Engine, Library & Player UI)

### 1. `lib/model/track.dart`
**What to do:** Add one optional field `coverAsset` so each song can show its cover image.

```dart
class Track {
  final String id;
  final String title;
  final int durationSec;
  final String genre;
  final String? artistName;
  final String? albumTitle;
  final String? audioAsset;
  final String? coverAsset; // <-- ADD THIS (can be null if no image)
  final String? localFilePath;

  Track({
    required this.id,
    required this.title,
    this.durationSec = 0,
    this.genre = 'Unknown',
    this.artistName,
    this.albumTitle,
    this.audioAsset,
    this.coverAsset, // <-- ADD THIS
    this.localFilePath,
  });
}
```

---

### 2. `lib/service/player_service.dart`
**What to do:** Fix a small typo in `loadQueue()`. Use `_queue` (the real list) instead of `queue` (the getter copy).

```dart
    } else if (startIndex >= _queue.length) {
      _currentIndex = _queue.length - 1; // changed from: queue.length - 1
    } else {
```

---

### 3. `lib/service/library_service.dart`
**What to do:** Add a `loadDefaultTracks()` method that fills the library with your 50 songs.

```dart
  void loadDefaultTracks() {
    const String base = 'lib/asset/yt2mp3-batch-9ffc357d';

    loadTracks([
      Track(
        id: 't1',
        title: 'Someday in the Rain',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 217,
        audioAsset: '$base/Mann Doss - Someday in the rain (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Someday in the rain (Audio).jpg',
      ),
      // Copy this Track(...) block for t2 through t50!
      // Make sure each filename matches the real file in lib/asset/.
    ]);
  }
```

---

### 4. Asset File Loader (3 small files in `lib/service/`)
**Why we need this:** Android's audio player sometimes fails to open bundled asset files that have spaces or Khmer letters in the filename. So on phones/desktops, we copy the MP3 into a temporary folder with a safe filename first. On web, we don't need temp files.

#### `lib/service/asset_file_loader.dart`
This file picks the right version automatically (web vs phone/desktop):
```dart
export 'asset_file_loader_stub.dart'
    if (dart.library.io) 'asset_file_loader_io.dart';
```

#### `lib/service/asset_file_loader_stub.dart` (for Web)
```dart
// Web doesn't use temp files, so this throws an error if called on Web.
Future<String> extractAssetToTempFile(String assetPath) {
  throw UnsupportedError(
    'extractAssetToTempFile is not supported on this platform.',
  );
}
```

#### `lib/service/asset_file_loader_io.dart` (for Android / iOS / Desktop)
```dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> extractAssetToTempFile(String assetPath) async {
  // 1. Find (or create) a cache folder inside the device's temp directory.
  final Directory tempRoot = await getTemporaryDirectory();
  final Directory cacheDir = Directory(p.join(tempRoot.path, 'tune_vault_audio'));
  if (!await cacheDir.exists()) {
    await cacheDir.create(recursive: true);
  }

  // 2. Make a safe filename (replace spaces/symbols so Android can read it).
  final String safeName = assetPath
      .replaceAll('/', '_')
      .replaceAll(' ', '_')
      .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  final File targetFile = File(p.join(cacheDir.path, safeName));

  // 3. If we already copied this song before, reuse it right away.
  if (await targetFile.exists() && await targetFile.length() > 0) {
    return targetFile.path;
  }

  // 4. Read the MP3 bytes from app assets and save them to the temp file.
  final ByteData data = await rootBundle.load(assetPath);
  final Uint8List bytes = data.buffer.asUint8List(
    data.offsetInBytes,
    data.lengthInBytes,
  );
  await targetFile.writeAsBytes(bytes, flush: true);

  return targetFile.path;
}
```
> **Note:** On the `restructure` branch, `safeName` uses a short hash function (`_fnv1aHex`). Using `replaceAll` or a hash both work — the hash is just shorter and avoids duplicate names for Khmer titles.

---

### 5. `lib/service/playback_controller.dart` (NEW)
**What this class does:** It is the "remote control" for the app. It holds:
- `PlayerService` (tracks queue, shuffle, repeat)
- `HistoryService` (records played songs)
- `AudioPlayer` from `just_audio` (plays the real sound)

Because it `extends ChangeNotifier`, any screen listening to it updates automatically when a song starts, pauses, or moves forward.

```dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/asset_file_loader.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/player_service.dart';

class PlaybackController extends ChangeNotifier {
  final PlayerService playerService;
  final HistoryService historyService;
  final AudioPlayer _audioPlayer;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _errorMessage;

  // Helps ignore old song loads if the user taps another song quickly.
  int _loadToken = 0;
  bool _isDisposed = false;

  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration?> _durationSub;
  late final StreamSubscription<PlayerState> _stateSub;

  PlaybackController({
    required this.playerService,
    required this.historyService,
    AudioPlayer? audioPlayer,
  }) : _audioPlayer = audioPlayer ?? AudioPlayer() {
    // Listen to current song position (updates the slider).
    _positionSub = _audioPlayer.positionStream.listen((Duration pos) {
      _position = pos;
      _safeNotify();
    });

    // Listen to total song length.
    _durationSub = _audioPlayer.durationStream.listen((Duration? dur) {
      if (dur != null) {
        _duration = dur;
        _safeNotify();
      }
    });

    // Listen for when a song finishes so we can play the next one.
    _stateSub = _audioPlayer.playerStateStream.listen((PlayerState state) {
      if (state.processingState == ProcessingState.completed) {
        _handleTrackCompleted();
      } else {
        _safeNotify();
      }
    });
  }

  // Easy getters for the UI to read.
  Track? get currentTrack {
    return playerService.currentTrack;
  }

  List<Track> get queue {
    return playerService.queue;
  }

  bool get isPlaying {
    return playerService.isPlaying;
  }

  bool get isShuffled {
    return playerService.isShuffled;
  }

  RepeatMode get repeatMode {
    return playerService.repeatMode;
  }

  Duration get position {
    return _position;
  }

  Duration get duration {
    if (_duration > Duration.zero) {
      return _duration;
    }
    final int fallbackSec = currentTrack?.durationSec ?? 0;
    return Duration(seconds: fallbackSec);
  }

  String? get errorMessage {
    return _errorMessage;
  }

  Future<void> playPlaylist(Playlist playlist, {int startIndex = 0}) async {
    await playQueue(playlist.tracks, startIndex: startIndex);
  }

  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    playerService.loadQueue(tracks, startIndex: startIndex);
    final Track? track = playerService.currentTrack;

    if (track == null) {
      _loadToken++;
      await _audioPlayer.stop();
      _position = Duration.zero;
      _duration = Duration.zero;
      _errorMessage = null;
      _safeNotify();
      return;
    }

    await _loadAndPlay(track);
  }

  Future<void> togglePlayPause() async {
    final Track? track = playerService.currentTrack;
    if (track == null) return;

    if (playerService.isPlaying) {
      playerService.pause();
      _safeNotify();
      await _audioPlayer.pause();
    } else if (_errorMessage != null ||
        _audioPlayer.processingState == ProcessingState.idle) {
      await _loadAndPlay(track);
    } else {
      playerService.play();
      _safeNotify();
      await _audioPlayer.play();
    }
  }

  Future<void> seek(Duration target) async {
    Duration clamped = target;
    if (clamped < Duration.zero) {
      clamped = Duration.zero;
    } else if (duration > Duration.zero && clamped > duration) {
      clamped = duration;
    }
    _position = clamped;
    _safeNotify();
    await _audioPlayer.seek(clamped);
  }

  Future<void> next() async {
    final Track? nextTrack = playerService.next();
    if (nextTrack == null) {
      _loadToken++;
      await _audioPlayer.stop();
      _position = Duration.zero;
      _safeNotify();
      return;
    }
    await _loadAndPlay(nextTrack, autoPlay: playerService.isPlaying);
  }

  Future<void> previous() async {
    // If more than 3 seconds in, restart the song instead of going back.
    if (_position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    final Track? prevTrack = playerService.previous();
    if (prevTrack == null) {
      await seek(Duration.zero);
      return;
    }
    await _loadAndPlay(prevTrack, autoPlay: playerService.isPlaying);
  }

  void toggleShuffle() {
    playerService.toggleShuffle();
    _safeNotify();
  }

  void cycleRepeatMode() {
    if (playerService.repeatMode == RepeatMode.off) {
      playerService.setRepeatMode(RepeatMode.all);
    } else if (playerService.repeatMode == RepeatMode.all) {
      playerService.setRepeatMode(RepeatMode.one);
    } else {
      playerService.setRepeatMode(RepeatMode.off);
    }
    _safeNotify();
  }

  Future<void> _handleTrackCompleted() async {
    if (playerService.repeatMode == RepeatMode.one) {
      await _audioPlayer.seek(Duration.zero);
      _position = Duration.zero;
      _safeNotify();
      _audioPlayer.play();
      return;
    }

    final Track? nextTrack = playerService.next();
    if (nextTrack == null) {
      _loadToken++;
      _position = Duration.zero;
      await _audioPlayer.stop();
      _safeNotify();
      return;
    }
    await _loadAndPlay(nextTrack);
  }

  Future<void> _loadAndPlay(Track track, {bool autoPlay = true}) async {
    final int token = ++_loadToken;
    _position = Duration.zero;
    _duration = Duration(seconds: track.durationSec);
    _errorMessage = null;

    if (autoPlay) {
      playerService.play();
    }
    _safeNotify();

    try {
      await _audioPlayer.stop();
      if (_isDisposed || token != _loadToken) return;

      final String? path = track.sourcePath;
      if (path == null || path.trim().isEmpty) {
        throw StateError('Track "${track.title}" has no audio source.');
      }

      if (track.isImported) {
        await _audioPlayer.setFilePath(path);
      } else if (kIsWeb) {
        // On web, load bytes and convert to a data URI.
        final ByteData data = await rootBundle.load(path);
        if (_isDisposed || token != _loadToken) return;
        final Uint8List bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final Uri dataUri = Uri.dataFromBytes(bytes, mimeType: 'audio/mpeg');
        await _audioPlayer.setUrl(dataUri.toString());
      } else {
        // On mobile/desktop, extract asset to temp file first.
        final String localPath = await extractAssetToTempFile(path);
        if (_isDisposed || token != _loadToken) return;
        await _audioPlayer.setFilePath(localPath);
      }

      if (_isDisposed || token != _loadToken) return;

      // Record this song in listening history for DiscoverScreen.
      historyService.logPlay(track: track, secondsPlayed: 0);
      _safeNotify();

      if (autoPlay) {
        // Note: we don't `await` play() so switching songs stays fast on web.
        _audioPlayer.play().catchError((Object e) {
          if (token == _loadToken && !_isDisposed) {
            playerService.pause();
            _errorMessage = 'Could not play "${track.title}"';
            _safeNotify();
          }
        });
      }
    } on PlayerInterruptedException {
      // Normal when user clicks another song while one is still loading.
    } catch (e) {
      if (_isDisposed || token != _loadToken) return;
      await _audioPlayer.stop();
      playerService.pause();
      _errorMessage = 'Could not play "${track.title}"';
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _loadToken++;
    _positionSub.cancel();
    _durationSub.cancel();
    _stateSub.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
```

---

### 6. `lib/ui/widget/music_tile.dart` (NEW)
**What this widget does:** Shows one song row (cover image, title, artist + duration, optional button on the right). Reused in `LibraryScreen`, `PlaylistDetailScreen`, and `DiscoverScreen`.

```dart
import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class SongTile extends StatelessWidget {
  final Track track;
  final bool isActive;
  final VoidCallback onTap;
  final Widget? trailing;

  const SongTile({
    super.key,
    required this.track,
    required this.onTap,
    this.isActive = false,
    this.trailing,
  });

  // Turns seconds like 217 into "3:37".
  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final int minutes = seconds ~/ 60; // whole minutes
    final int remSeconds = seconds % 60; // leftover seconds
    final String secText = remSeconds.toString().padLeft(2, '0');
    return '$minutes:$secText';
  }

  Widget _buildFallbackCover() {
    return Container(
      width: 48,
      height: 48,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, color: AppColors.accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String durationText = _formatDuration(track.durationSec);
    final String artistText = track.artistName ?? 'Unknown Artist';
    final String subtitleText = durationText.isNotEmpty
        ? '$artistText • $durationText'
        : artistText;

    return Material(
      color: isActive ? AppColors.blush : AppColors.white,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: track.coverAsset != null
              ? Image.asset(
                  track.coverAsset!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildFallbackCover(),
                )
              : _buildFallbackCover(),
        ),
        title: Text(
          track.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isActive ? AppColors.accent : AppColors.ink,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitleText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        trailing: trailing ??
            (isActive
                ? const Icon(Icons.equalizer, color: AppColors.accent)
                : null),
      ),
    );
  }
}
```

---

### 7. `lib/ui/widget/mini_music_player.dart` (NEW)
**What this widget does:** The small player bar that sits right above the bottom navbar. It stays hidden until a song is selected, and tapping it opens the big `MusicPlayer` sheet.

```dart
import 'package:flutter/material.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/music_player.dart';

class MiniMusicPlayer extends StatelessWidget {
  final PlaybackController playback;

  const MiniMusicPlayer({super.key, required this.playback});

  void _openFullPlayer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.9, // Takes 90% of screen height
          child: MusicPlayer(playback: playback),
        );
      },
    );
  }

  Widget _fallbackCover() {
    return Container(
      width: 46,
      height: 46,
      color: AppColors.blush,
      child: const Icon(Icons.music_note, color: AppColors.accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final track = playback.currentTrack;

        // If no song is playing yet, show nothing.
        if (track == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Card(
            elevation: 2,
            margin: EdgeInsets.zero,
            color: AppColors.rose,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              onTap: () => _openFullPlayer(context),
              contentPadding: const EdgeInsets.only(left: 10, right: 4),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: track.coverAsset != null
                    ? Image.asset(
                        track.coverAsset!,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallbackCover(),
                      )
                    : _fallbackCover(),
              ),
              title: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                playback.errorMessage ?? (track.artistName ?? 'Unknown Artist'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: playback.errorMessage != null
                      ? Colors.red
                      : AppColors.muted,
                  fontSize: 12,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous, color: AppColors.ink),
                    onPressed: playback.previous,
                  ),
                  IconButton(
                    icon: Icon(
                      playback.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppColors.accent,
                    ),
                    onPressed: playback.togglePlayPause,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next, color: AppColors.ink),
                    onPressed: playback.next,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
```

---

### 8. `lib/ui/widget/music_player.dart` (NEW)
**What this widget does:** The big "Now Playing" screen inside the bottom sheet (cover art, title, slider, play/pause/skip/shuffle/repeat).

> **Important:** Write `import 'package:flutter/material.dart' hide RepeatMode;` so Flutter's built-in `RepeatMode` doesn't clash with ours in `player_service.dart`.

Steps inside `build()`:
1. Wrap everything in `ListenableBuilder(listenable: playback, ...)`.
2. If `playback.currentTrack == null`, return centered `'No track selected'`.
3. Calculate slider values safely so the slider never crashes:
   ```dart
   final double totalSec = playback.duration.inSeconds.toDouble();
   final double maxSec = totalSec > 0 ? totalSec : 1.0;
   final double currentSec = playback.position.inSeconds
       .toDouble()
       .clamp(0.0, maxSec);
   ```
4. Helper for the repeat icon:
   ```dart
   IconData _repeatIcon(RepeatMode mode) {
     if (mode == RepeatMode.one) {
       return Icons.repeat_one;
     }
     return Icons.repeat;
   }
   ```
5. Build a vertical `Column` inside `SafeArea` + `Padding(horizontal: 24, vertical: 16)`:
   - Drag handle (`Container` 40×4, `AppColors.line`)
   - Header row: down-arrow button (`Navigator.of(context).pop()`), `'Now Playing'`, `SizedBox(width: 48)`
   - Cover image (`260×260`, `ClipRRect` radius `20`, with `_fallbackArt()`)
   - Title text (`22`, bold) + artist text (`15`, muted) + optional red `errorMessage`
   - `Slider` calling `playback.seek(Duration(seconds: value.toInt()))`
   - Row with current time & total time (`MM:SS`)
   - Controls row: Shuffle, Previous, Play/Pause (`CircleAvatar`), Next, Repeat

---

### 9. `lib/ui/screens/library.dart`
**What to do:** Show a search box and all matching songs. Tapping a song plays it. Tapping the trailing `+` icon opens a bottom sheet to add that song to a playlist.

**Key pieces:**
- Use `StatefulWidget` so typing in the search bar updates `_query` via `setState()`.
- Always dispose `_searchController` inside `dispose()`.
- Filter tracks with `final tracks = widget.library.searchTracks(_query);`.
- Wrap `ListView.separated` in `ListenableBuilder(listenable: widget.playback, ...)` so the active song highlights immediately when songs change.
- For the "Add to playlist" sheet:
  ```dart
  void _showAddToPlaylistSheet(Track track) {
    final playlists = widget.playlistService.playlists;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text('Add "${track.title}" to playlist')),
              const Divider(height: 1),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No playlists yet. Create one in the Playlist tab.'),
                )
              else
                for (final playlist in playlists)
                  ListTile(
                    leading: const Icon(Icons.queue_music, color: AppColors.accent),
                    title: Text(playlist.name),
                    subtitle: Text('${playlist.trackCount} tracks'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      try {
                        widget.playlistService.addTrack(playlist, track);
                        widget.onPlaylistsChanged(); // Tells Playlist tab to refresh!
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added to "${playlist.name}"')),
                        );
                      } on StateError catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    },
                  ),
            ],
          ),
        );
      },
    );
  }
  ```

---

### 10. `test/library_service_test.dart`
**What to do:** Add one test at the bottom of `main()` to verify `loadDefaultTracks()` works.

```dart
  test('loadDefaultTracks seeds catalog tracks with audio and cover assets', () {
    final libraryService = LibraryService();
    libraryService.loadDefaultTracks();

    expect(libraryService.tracks.length, 50);
    for (final track in libraryService.tracks) {
      expect(track.audioAsset, isNotNull);
      expect(track.coverAsset, isNotNull);
    }
  });
```

---

## Phase 1B — Chhay (App Shell, Navigation, Playlists & Discover UI)

### 1. `lib/main.dart`
**What to do:** Wrap `MaterialApp` in a clean `TuneVaultApp` widget so tests can load it easily.

```dart
import 'package:flutter/material.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';

void main() {
  runApp(const TuneVaultApp());
}

class TuneVaultApp extends StatelessWidget {
  const TuneVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeShell(),
    );
  }
}
```

---

### 2. `lib/ui/widget/bottom_navbar.dart`
**What to do:** Keep the 3 tabs in an `enum` so you never misspell tab names or indexes.

```dart
enum NavTabs {
  library(label: 'Library', icon: Icons.home_outlined),
  playlist(label: 'Playlist', icon: Icons.music_note_outlined),
  discover(label: 'Discover', icon: Icons.auto_awesome_outlined);

  const NavTabs({required this.label, required this.icon});
  final String label;
  final IconData icon;
}
```

Each `BottomNavItem` shows:
- `AppColors.accent` + `FontWeight.w600` when `isSelected` is `true`.
- `AppColors.muted` + `FontWeight.w400` when `isSelected` is `false`.

---

### 3. `lib/service/discover_service.dart`
**What to do:** In `generateDiscoverMix()`, add an early return when the user hasn't played any songs yet:

```dart
    if (favoriteGenre == null) {
      return mix; // Return empty playlist instead of looping for nothing
    }
```

---

### 4. `lib/ui/screens/home_shell.dart`
**What this screen does:** It is the **owner** of all 6 services. It creates them once in `initState()` and passes them to the 3 tab screens and `MiniMusicPlayer`.

> **Why `IndexedStack`?** It keeps all 3 tabs alive in memory so switching tabs doesn't lose your scroll position or search text.  
> **Why `ValueNotifier<int> playlistsRevision`?** Whenever a playlist is created, deleted, or edited, we do `playlistsRevision.value++`. That tells `PlaylistScreen` to rebuild!

```dart
class _HomeShellState extends State<HomeShell> {
  NavTabs currentTab = NavTabs.library;

  late final LibraryService libraryService;
  late final PlaylistService playlistService;
  late final HistoryService historyService;
  late final DiscoverService discoverService;
  late final PlayerService playerService;
  late final PlaybackController playbackController;
  final ValueNotifier<int> playlistsRevision = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    libraryService = LibraryService();
    libraryService.loadDefaultTracks();

    playlistService = PlaylistService();
    historyService = HistoryService();
    discoverService = DiscoverService(
      history: historyService,
      library: libraryService,
    );
    playerService = PlayerService();
    playbackController = PlaybackController(
      playerService: playerService,
      historyService: historyService,
    );
  }

  @override
  void dispose() {
    playbackController.dispose();
    playlistsRevision.dispose();
    super.dispose();
  }

  void _notifyPlaylistsChanged() {
    playlistsRevision.value++;
  }

  void onScreenChange(NavTabs tab) {
    setState(() {
      currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'TuneVault',
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: currentTab.index,
              children: [
                LibraryScreen(
                  library: libraryService,
                  playback: playbackController,
                  playlistService: playlistService,
                  onPlaylistsChanged: _notifyPlaylistsChanged,
                ),
                PlaylistScreen(
                  playlistService: playlistService,
                  playback: playbackController,
                  revision: playlistsRevision,
                  onPlaylistsChanged: _notifyPlaylistsChanged,
                ),
                DiscoverScreen(
                  discoverService: discoverService,
                  playback: playbackController,
                ),
              ],
            ),
          ),
          MiniMusicPlayer(playback: playbackController),
        ],
      ),
      bottomNavigationBar: BottomNavbar(
        currentTab: currentTab,
        onTap: onScreenChange,
      ),
    );
  }
}
```

---

### 5. `lib/ui/screens/playlist.dart`
**What to do:** Two widgets in this file:
1. **`PlaylistScreen`** — shows the list of playlists, a **New** button (dialog), and a **Delete** button on each row.
2. **`_PlaylistDetailScreen`** — opens when you tap a playlist (`Navigator.push`). Shows its songs, plays a song when tapped, and lets you remove a song.

**Create playlist dialog snippet:**
```dart
Future<void> _showCreatePlaylistDialog(BuildContext context) async {
  final controller = TextEditingController();
  final String? name = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('New Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: () {
              Navigator.of(dialogContext).pop(controller.text.trim());
            },
            child: const Text('Create'),
          ),
        ],
      );
    },
  );
  controller.dispose();

  if (name == null || name.isEmpty || !context.mounted) return;

  try {
    playlistService.createPlaylist(
      id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
    );
    onPlaylistsChanged(); // Refresh the list!
  } on StateError catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
  } on ArgumentError catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.toString())));
  }
}
```

**Note for `_PlaylistDetailScreen`:** Use `Listenable.merge([revision, playback])` in `ListenableBuilder` so the screen refreshes both when a song is removed **and** when the active song changes.

---

### 6. `lib/ui/screens/discover.dart`
**What to do:** Show two sections built from `DiscoverService`:
1. **Discover Mix** (recommended songs matching your most-played genre)
2. **Recently Played** (last 20 songs you played)

```dart
class DiscoverScreen extends StatelessWidget {
  final DiscoverService discoverService;
  final PlaybackController playback;

  const DiscoverScreen({
    super.key,
    required this.discoverService,
    required this.playback,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final recentLogs = discoverService.getRecentlyPlayed();
        final discoverMix = discoverService.generateDiscoverMix(
          playlistId: 'discover-mix',
        );
        final mixTracks = discoverMix.tracks;
        final recentQueue = recentLogs.map((log) => log.track).toList();
        final String? activeId = playback.currentTrack?.id;

        if (recentLogs.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Play a few songs from your Library to unlock Recently Played and your Discover Mix.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 15),
              ),
            ),
          );
        }

        return ListView(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Discover Mix',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            for (int i = 0; i < mixTracks.length; i++)
              SongTile(
                track: mixTracks[i],
                isActive: mixTracks[i].id == activeId,
                onTap: () => playback.playPlaylist(discoverMix, startIndex: i),
              ),
            const Divider(height: 24, color: AppColors.line),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(
                'Recently Played',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            for (int i = 0; i < recentLogs.length; i++)
              SongTile(
                track: recentLogs[i].track,
                isActive: recentLogs[i].track.id == activeId,
                onTap: () => playback.playQueue(recentQueue, startIndex: i),
              ),
          ],
        );
      },
    );
  }
}
```

---

### 7. `test/widget_test.dart`
**What to do:** Replace the default counter test with a simple smoke test that checks if the app loads and switches tabs.

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tune_vault/main.dart';

void main() {
  testWidgets('TuneVault loads library tracks and switches tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TuneVaultApp());

    // Library tab checks
    expect(find.text('TuneVault'), findsOneWidget);
    expect(find.text('Someday in the Rain'), findsOneWidget);

    // Switch to Playlist tab
    await tester.tap(find.text('Playlist'));
    await tester.pumpAndSettle();
    expect(find.text('Your Playlists'), findsOneWidget);

    // Switch to Discover tab
    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Play a few songs from your Library'),
      findsOneWidget,
    );
  });
}
```

---

## Phase 2 — Merge Order

1. Merge **Phase 0** (`pubspec.yaml` + assets) first.
2. **Hab** and **Chhay** work in parallel (no overlapping files).
3. Merge **Hab's PR** first so `PlaybackController`, `SongTile`, `MiniMusicPlayer`, and `LibraryScreen` exist.
4. **Chhay** pulls/rebases onto `feat/app-implementation`, checks imports, and merges.

---

## Phase 3 — Verification Checklist

- [ ] `flutter analyze` — 0 errors.
- [ ] `flutter test` — all tests pass.
- [ ] Library shows 50 songs and search filters properly.
- [ ] Tapping a song plays audio and shows `MiniMusicPlayer`.
- [ ] `MusicPlayer` sheet controls (play/pause, seek, next, prev, shuffle, repeat) work.
- [ ] Create playlist → add song from Library → open playlist → play → remove song → delete playlist.
- [ ] Playing songs populates **Recently Played** and **Discover Mix** in Discover tab.
