import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/add_songs_sheet.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final Playlist playlist;
  final LibraryService libraryService;
  final PlaylistService playlistService;
  final PlaybackController playback;
  final ValueNotifier<int> revision;
  final VoidCallback onPlaylistsChanged;

  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
    required this.libraryService,
    required this.playlistService,
    required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    final remSeconds = seconds % 60;
    return '$minutes:${remSeconds.toString().padLeft(2, '0')}';
  }

  String _formatMeta(List<Track> tracks) {
    final songLabel = tracks.length == 1 ? '1 song' : '${tracks.length} songs';
    final totalSeconds = tracks.fold(0, (sum, t) => sum + t.durationSec);
    if (totalSeconds <= 0) return songLabel;

    final minutes = (totalSeconds / 60).round();
    // Avoid showing "0 min" for very short playlists.
    final durationLabel = minutes == 0 ? '< 1 min' : '$minutes min';
    return '$songLabel · $durationLabel';
  }

  void _playShuffled(List<Track> tracks) {
    // Copy first so shuffling doesn't reorder the saved playlist.
    final shuffled = List<Track>.of(tracks)..shuffle();
    playback.playQueue(shuffled, startIndex: 0);
  }

  Future<void> _openAddSongsSheet(BuildContext context) async {
    final existingIds = playlist.tracks.map((t) => t.id).toSet();
    final selected = await AddSongsSheet.show(
      context,
      libraryService: libraryService,
      existingTrackIds: existingIds,
    );
    if (selected == null || selected.isEmpty) return;

    for (final track in selected) {
      playlistService.addTrack(playlist, track);
    }
    onPlaylistsChanged();
  }

  Widget _buildTopBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            color: theme.colorScheme.onSurface,
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Text(
              'Playlist',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 24),
            tooltip: 'Add songs',
            color: theme.colorScheme.onSurface,
            onPressed: () => _openAddSongsSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCover(List<Track> tracks) {
    // Use the playlist's own cover, or fall back to its first song's cover.
    final coverPath = playlist.coverAsset ??
        (tracks.isNotEmpty ? tracks.first.coverAsset : null);
    const fallback = _FallbackCover(iconSize: 48);

    return Container(
      width: 184,
      height: 184,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: coverPath != null
            ? Image.asset(
                coverPath,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }

  Widget _buildActionButtons(ThemeData theme, List<Track> tracks) {
    final hasTracks = tracks.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  disabledBackgroundColor:
                      AppColors.pink.withValues(alpha: 0.45),
                  disabledForegroundColor:
                      AppColors.ink.withValues(alpha: 0.45),
                  textStyle: theme.textTheme.labelLarge,
                ),
                onPressed: hasTracks
                    ? () => playback.playQueue(tracks, startIndex: 0)
                    : null,
                icon: const Icon(Icons.play_arrow_outlined, size: 20),
                label: const Text('Play all'),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blush,
                  disabledBackgroundColor:
                      AppColors.blush.withValues(alpha: 0.55),
                  disabledForegroundColor: AppColors.ink.withValues(alpha: 0.4),
                  textStyle: theme.textTheme.labelLarge,
                ),
                onPressed: hasTracks ? () => _playShuffled(tracks) : null,
                icon: const Icon(Icons.shuffle, size: 18),
                label: const Text('Shuffle'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, List<Track> tracks) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.rose.withValues(alpha: 0.78),
            AppColors.blush.withValues(alpha: 0.7),
            AppColors.white,
          ],
          stops: const [0.0, 0.56, 1.0],
        ),
      ),
      child: SafeArea(
        // Only pad the top so the gradient bleeds behind the status bar;
        // HomeShell handles bottom safe-area spacing.
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(context, theme),
            const SizedBox(height: 12),
            _buildHeroCover(tracks),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                playlist.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 4),
            Text(_formatMeta(tracks), style: theme.textTheme.bodySmall),
            const SizedBox(height: 20),
            _buildActionButtons(theme, tracks),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackCover(Track track) {
    const fallback = _FallbackCover();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 48,
        height: 48,
        child: track.coverAsset != null
            ? Image.asset(
                track.coverAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }

  Widget _buildTrackRow(
    ThemeData theme,
    List<Track> tracks,
    int index,
    String? activeId,
  ) {
    final track = tracks[index];
    // Highlight the row that is currently playing.
    final isActive = track.id == activeId;
    final durationText = _formatDuration(track.durationSec);
    final titleColor =
        isActive ? theme.colorScheme.tertiary : theme.colorScheme.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => playback.playQueue(tracks, startIndex: index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.blush : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTrackCover(track),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: titleColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    track.artistName ?? 'Unknown Artist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (durationText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 2),
                child: Text(durationText, style: theme.textTheme.labelSmall),
              ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_horiz,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'remove') {
                  playlistService.removeTrack(playlist, track);
                  onPlaylistsChanged();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove from playlist'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // Rebuild when either the playlist tracks or the active song changes.
      body: ListenableBuilder(
        listenable: Listenable.merge([revision, playback]),
        builder: (context, _) {
          final tracks = playlist.tracks;
          final activeId = playback.currentTrack?.id;

          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              _buildHeader(context, tracks),
              if (tracks.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                  child: Text(
                    'This playlist is empty.\nTap + above to add songs.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else
                for (int i = 0; i < tracks.length; i++)
                  _buildTrackRow(theme, tracks, i, activeId),
            ],
          );
        },
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final double iconSize;

  const _FallbackCover({this.iconSize = 24});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.rose,
      child: Center(
        child: Icon(Icons.music_note, size: iconSize, color: AppColors.accent),
      ),
    );
  }
}
