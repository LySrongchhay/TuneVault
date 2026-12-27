import 'package:flutter/material.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/add_songs_sheet.dart';
import 'package:tune_vault/ui/widget/mini_player.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final Playlist playlist;
  final LibraryService libraryService;
  final PlaylistService playlistService;
  final PlaybackController playback;

  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
    required this.libraryService,
    required this.playlistService,
    required this.playback,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  void _playShuffled(List<Track> tracks) {
    // Copy first so shuffling doesn't reorder the saved playlist.
    final shuffled = List<Track>.of(tracks)..shuffle();
    widget.playback.playQueue(shuffled, startIndex: 0);
  }

  void _removeTrack(Track track) {
    widget.playlistService.removeTrack(widget.playlist, track);
    setState(() {});
  }

  void _moveTrack(int fromIndex, int toIndex) {
    widget.playlistService.moveTrack(widget.playlist, fromIndex, toIndex);
    setState(() {});
  }

  Future<void> _openAddSongsSheet(BuildContext context) async {
    final existingIds = widget.playlist.tracks.map((t) => t.id).toSet();
    final selected = await AddSongsSheet.show(
      context,
      libraryService: widget.libraryService,
      existingTrackIds: existingIds,
    );
    if (selected == null || selected.isEmpty || !mounted) return;

    for (final track in selected) {
      widget.playlistService.addTrack(widget.playlist, track);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Rebuild when the active song changes.
      body: ListenableBuilder(
        listenable: widget.playback,
        builder: (context, _) {
          final tracks = widget.playlist.tracks;
          final activeId = widget.playback.currentTrack?.id;

          return Column(
            children: [
              // Keep the entire header pinned; only the track list scrolls below.
              _PlaylistDetailHeader(
                playlist: widget.playlist,
                tracks: tracks,
                onBackTap: () => Navigator.of(context).pop(),
                onAddTap: () => _openAddSongsSheet(context),
                onPlayAllTap: () =>
                    widget.playback.playQueue(tracks, startIndex: 0),
                onShuffleTap: () => _playShuffled(tracks),
              ),
              Expanded(
                child: tracks.isEmpty
                    ? const _EmptyPlaylistMessage()
                    : CustomScrollView(
                        slivers: [
                          SliverPadding(
                            // Keep the last song clear of the phone's bottom bar/indicator.
                            padding: EdgeInsets.only(
                              bottom: 16 + MediaQuery.paddingOf(context).bottom,
                            ),
                            sliver: SliverReorderableList(
                              itemCount: tracks.length,
                              onReorderItem: _moveTrack,
                              proxyDecorator: (child, index, animation) {
                                return Material(
                                  color: Colors.transparent,
                                  child: child,
                                );
                              },
                              itemBuilder: (context, index) {
                                final track = tracks[index];
                                return Dismissible(
                                  key: Key(track.id),

                                  onDismissed: (direction) =>
                                      _removeTrack(track),
                                  child: ReorderableDelayedDragStartListener(
                                    index: index,
                                    child: _PlaylistTrackRow(
                                      track: track,
                                      isActive: track.id == activeId,
                                      onTap: () => widget.playback.playQueue(
                                        tracks,
                                        startIndex: index,
                                      ),
                                      onRemove: () => _removeTrack(track),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: MiniPlayer(playbackController: widget.playback)
      )
    );
  }
}

class _PlaylistDetailHeader extends StatelessWidget {
  final Playlist playlist;
  final List<Track> tracks;
  final VoidCallback onBackTap;
  final VoidCallback onAddTap;
  final VoidCallback onPlayAllTap;
  final VoidCallback onShuffleTap;

  const _PlaylistDetailHeader({
    required this.playlist,
    required this.tracks,
    required this.onBackTap,
    required this.onAddTap,
    required this.onPlayAllTap,
    required this.onShuffleTap,
  });

  String _formatMeta(List<Track> tracks) {
    final songLabel = tracks.length == 1 ? '1 song' : '${tracks.length} songs';
    final totalSeconds = tracks.fold(0, (sum, t) => sum + t.durationSec);
    if (totalSeconds <= 0) return songLabel;

    final minutes = (totalSeconds / 60).round();
    // Avoid showing "0 min" for very short playlists.
    final durationLabel = minutes == 0 ? '< 1 min' : '$minutes min';
    return '$songLabel · $durationLabel';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Use the playlist's own cover, or fall back to its first song's cover.
    final coverPath =
        playlist.coverAsset ??
        (tracks.isNotEmpty ? tracks.first.coverAsset : null);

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
        // bottom padding is applied to the track list below.
        bottom: false,
        child: Column(
          children: [
            _DetailTopBar(onBackTap: onBackTap, onAddTap: onAddTap),
            const SizedBox(height: 12),
            Container(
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
              child: _CoverArt(
                assetPath: coverPath,
                size: 184,
                borderRadius: 18,
                fallbackIconSize: 48,
              ),
            ),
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
            _ActionButtons(
              hasTracks: tracks.isNotEmpty,
              onPlayAllTap: onPlayAllTap,
              onShuffleTap: onShuffleTap,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  final VoidCallback onBackTap;
  final VoidCallback onAddTap;

  const _DetailTopBar({required this.onBackTap, required this.onAddTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            color: theme.colorScheme.onSurface,
            onPressed: onBackTap,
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
            onPressed: onAddTap,
          ),
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool hasTracks;
  final VoidCallback onPlayAllTap;
  final VoidCallback onShuffleTap;

  const _ActionButtons({
    required this.hasTracks,
    required this.onPlayAllTap,
    required this.onShuffleTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 46,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  disabledBackgroundColor: AppColors.pink.withValues(
                    alpha: 0.45,
                  ),
                  disabledForegroundColor: AppColors.ink.withValues(
                    alpha: 0.45,
                  ),
                  textStyle: theme.textTheme.labelLarge,
                ),
                onPressed: hasTracks ? onPlayAllTap : null,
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
                  disabledBackgroundColor: AppColors.blush.withValues(
                    alpha: 0.55,
                  ),
                  disabledForegroundColor: AppColors.ink.withValues(alpha: 0.4),
                  textStyle: theme.textTheme.labelLarge,
                ),
                onPressed: hasTracks ? onShuffleTap : null,
                icon: const Icon(Icons.shuffle, size: 18),
                label: const Text('Shuffle'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlaylistMessage extends StatelessWidget {
  const _EmptyPlaylistMessage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Text(
        'This playlist is empty.\nTap + above to add songs.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

class _PlaylistTrackRow extends StatelessWidget {
  final Track track;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _PlaylistTrackRow({
    required this.track,
    required this.isActive,
    required this.onTap,
    required this.onRemove,
  });

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    final remSeconds = seconds % 60;
    return '$minutes:${remSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final durationText = _formatDuration(track.durationSec);
    // Highlight the row that is currently playing.
    final titleColor = isActive
        ? theme.colorScheme.tertiary
        : theme.colorScheme.onSurface;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.blush : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _CoverArt(assetPath: track.coverAsset, size: 48, borderRadius: 12),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: titleColor,
                    ),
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
                if (value == 'remove') onRemove();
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
}

class _CoverArt extends StatelessWidget {
  final String? assetPath;
  final double size;
  final double borderRadius;
  final double fallbackIconSize;

  const _CoverArt({
    required this.assetPath,
    required this.size,
    required this.borderRadius,
    this.fallbackIconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = _FallbackCover(iconSize: fallbackIconSize);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: assetPath != null
            ? Image.asset(
                assetPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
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
