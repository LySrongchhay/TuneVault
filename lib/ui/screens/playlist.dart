import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
// TODO (after Hab's PR merges):
// import 'package:tune_vault/service/playback_controller.dart';
// import 'package:tune_vault/ui/widget/music_tile.dart';

class PlaylistScreen extends StatelessWidget {
  final PlaylistService playlistService;
  // TODO (after Hab's PR merges): final PlaybackController playback;
  final ValueNotifier<int> revision;
  final VoidCallback onPlaylistsChanged;

  const PlaylistScreen({
    super.key,
    required this.playlistService,
    // TODO: required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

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
      onPlaylistsChanged();
    } on StateError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message.toString())),
      );
    }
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Text(
                    'Your Playlists',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                    ),
                    onPressed: () => _showCreatePlaylistDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('New'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.line),
            Expanded(
              child: playlists.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No playlists yet. Tap "New" to create your first playlist.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted, fontSize: 15),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: playlists.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.line),
                      itemBuilder: (context, index) {
                        final playlist = playlists[index];
                        final count = playlist.trackCount;
                        final trackLabel =
                            count == 1 ? '1 track' : '$count tracks';

                        return ListTile(
                          leading: const Icon(
                            Icons.queue_music,
                            color: AppColors.accent,
                          ),
                          title: Text(
                            playlist.name,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            trackLabel,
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
                          onTap: () => context.push('/playlist/${playlist.id}'),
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

class PlaylistDetailScreen extends StatelessWidget {
  final Playlist playlist;
  final PlaylistService playlistService;
  // TODO (after Hab's PR merges): final PlaybackController playback;
  final ValueNotifier<int> revision;
  final VoidCallback onPlaylistsChanged;

  const PlaylistDetailScreen({
    super.key,
    required this.playlist,
    required this.playlistService,
    // TODO: required this.playback,
    required this.revision,
    required this.onPlaylistsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(
          playlist.name,
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListenableBuilder(
        // TODO (after Hab's PR merges): Listenable.merge([revision, playback]),
        listenable: revision,
        builder: (context, _) {
          final tracks = playlist.tracks;

          if (tracks.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'This playlist is empty. Add songs from your Library.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 15),
                ),
              ),
            );
          }

          return ListView.separated(
            itemCount: tracks.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.line),
            itemBuilder: (context, index) {
              final track = tracks[index];

              // TODO (after Hab's PR merges), replace ListTile with:
              // return SongTile(
              //   track: track,
              //   isActive: track.id == playback.currentTrack?.id,
              //   onTap: () => playback.playPlaylist(playlist, startIndex: index),
              //   trailing: IconButton(
              //     icon: const Icon(Icons.remove_circle_outline, color: AppColors.muted),
              //     onPressed: () {
              //       playlistService.removeTrack(playlist, track);
              //       onPlaylistsChanged();
              //     },
              //   ),
              // );
              return ListTile(
                leading: const Icon(Icons.music_note, color: AppColors.accent),
                title: Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  track.artistName ?? 'Unknown Artist',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.remove_circle_outline,
                    color: AppColors.muted,
                  ),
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
