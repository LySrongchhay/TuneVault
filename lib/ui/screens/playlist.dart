import 'package:flutter/material.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/playlist_detail.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/create_playlist_sheet.dart';

class PlaylistScreen extends StatelessWidget {
  final LibraryService libraryService;
  final PlaylistService playlistService;
  final PlaybackController playback;
  final ValueNotifier<int> revision;
  final VoidCallback onPlaylistsChanged;

  const PlaylistScreen({
    super.key,
    required this.libraryService,
    required this.playlistService,
    required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

  Future<void> _showCreatePlaylistSheet(BuildContext context) async {
    final String? name = await CreatePlaylistSheet.show(context);
    if (name == null || name.isEmpty || !context.mounted) return;

    try {
      playlistService.createPlaylist(
        id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
      );
      onPlaylistsChanged();
    } on StateError catch (e) {
      _showMessage(context, e.message);
    } on ArgumentError catch (e) {
      _showMessage(context, e.message.toString());
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _openPlaylist(BuildContext context, Playlist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaylistDetailScreen(
          playlist: playlist,
          libraryService: libraryService,
          playlistService: playlistService,
          playback: playback,
          revision: revision,
          onPlaylistsChanged: onPlaylistsChanged,
        ),
      ),
    );
  }

  void _deletePlaylist(Playlist playlist) {
    playlistService.deletePlaylist(playlistId: playlist.id);
    onPlaylistsChanged();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds whenever a playlist is created, deleted, or changed.
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: revision,
        builder: (context, _) {
          final playlists = playlistService.playlists;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PlaylistHeader(
                count: playlists.length,
                onCreateTap: () => _showCreatePlaylistSheet(context),
              ),
              Expanded(
                child: playlists.isEmpty
                    ? const _EmptyPlaylists()
                    : _PlaylistGrid(
                        playlists: playlists,
                        onOpen: (playlist) => _openPlaylist(context, playlist),
                        onDelete: _deletePlaylist,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlaylistHeader extends StatelessWidget {
  final int count;
  final VoidCallback onCreateTap;

  const _PlaylistHeader({
    required this.count,
    required this.onCreateTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countLabel = count == 1 ? '1 playlist' : '$count playlists';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Playlists', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 2),
              Text(countLabel, style: theme.textTheme.bodySmall),
            ],
          ),
          const Spacer(),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              textStyle: theme.textTheme.labelMedium,
            ),
            onPressed: onCreateTap,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New playlist'),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlaylists extends StatelessWidget {
  const _EmptyPlaylists();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          color: AppColors.blush,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.playlist_play,
              size: 32,
              color: theme.colorScheme.tertiary,
            ),
            const SizedBox(height: 8),
            Text(
              'No playlists yet',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Create a playlist to group your tracks.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistGrid extends StatelessWidget {
  final List<Playlist> playlists;
  final ValueChanged<Playlist> onOpen;
  final ValueChanged<Playlist> onDelete;

  const _PlaylistGrid({
    required this.playlists,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        // Tall enough for a square cover plus title and song count below.
        childAspectRatio: 0.72,
      ),
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        return _PlaylistCard(
          playlist: playlist,
          onTap: () => onOpen(playlist),
          onDelete: () => onDelete(playlist),
        );
      },
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  final Playlist playlist;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PlaylistCard({
    required this.playlist,
    required this.onTap,
    required this.onDelete,
  });

  String? _coverPathFor(Playlist playlist) {
    if (playlist.coverAsset != null) return playlist.coverAsset;
    if (playlist.tracks.isNotEmpty) return playlist.tracks.first.coverAsset;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coverPath = _coverPathFor(playlist);
    final songLabel =
        playlist.trackCount == 1 ? '1 song' : '${playlist.trackCount} songs';

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: coverPath != null
                  ? Image.asset(
                      coverPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _FallbackCover(),
                    )
                  : const _FallbackCover(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(songLabel, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_horiz,
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete playlist'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FallbackCover extends StatelessWidget {
  const _FallbackCover();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.rose,
      child: const Center(
        child: Icon(Icons.queue_music, size: 40, color: AppColors.accent),
      ),
    );
  }
}
