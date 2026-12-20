import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/music_tile.dart';

class PlaylistScreen extends StatelessWidget {
  final PlaylistService playlistService;
  final PlaybackController playback;
  final ValueListenable<int> revision;
  final VoidCallback onPlaylistsChanged;

  const PlaylistScreen({
    super.key,
    required this.playlistService,
    required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.isEmpty || !context.mounted) return;

    try {
      playlistService.createPlaylist(
        id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
      );
      onPlaylistsChanged();
    } on StateError catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message.toString())));
    }
  }

  void _openPlaylistDetail(BuildContext context, Playlist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _PlaylistDetailScreen(
          playlist: playlist,
          playlistService: playlistService,
          playback: playback,
          revision: revision,
          onPlaylistsChanged: onPlaylistsChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: revision,
      builder: (context, _) {
        final playlists = playlistService.playlists;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your Playlists',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                    ),
                    onPressed: () => _showCreatePlaylistDialog(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('New'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: playlists.isEmpty
                  ? const Center(
                      child: Text(
                        'No playlists yet.\nTap "New" to create one.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted),
                      ),
                    )
                  : ListView.separated(
                      itemCount: playlists.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.line),
                      itemBuilder: (context, index) {
                        final playlist = playlists[index];
                        return ListTile(
                          onTap: () => _openPlaylistDetail(context, playlist),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.rose,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.queue_music,
                              color: AppColors.accent,
                            ),
                          ),
                          title: Text(
                            playlist.name,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${playlist.trackCount} ${playlist.trackCount == 1 ? 'track' : 'tracks'}',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.muted,
                            ),
                            onPressed: () {
                              playlistService.deletePlaylist(
                                playlistId: playlist.id,
                              );
                              onPlaylistsChanged();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PlaylistDetailScreen extends StatelessWidget {
  final Playlist playlist;
  final PlaylistService playlistService;
  final PlaybackController playback;
  final ValueListenable<int> revision;
  final VoidCallback onPlaylistsChanged;

  const _PlaylistDetailScreen({
    required this.playlist,
    required this.playlistService,
    required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(playlist.name),
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([revision, playback]),
        builder: (context, _) {
          final tracks = playlist.tracks;
          if (tracks.isEmpty) {
            return const Center(
              child: Text(
                'No songs in this playlist yet.\nAdd songs from the Library tab.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            );
          }

          return ListView.separated(
            itemCount: tracks.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.line),
            itemBuilder: (context, index) {
              final track = tracks[index];
              return SongTile(
                track: track,
                isActive: playback.currentTrack?.id == track.id,
                onTap: () => playback.playPlaylist(playlist, startIndex: index),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: AppColors.muted),
                  onPressed: () {
                    playlistService.removeTrack(playlist, track);
                    onPlaylistsChanged();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
