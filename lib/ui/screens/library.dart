import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/music_tile.dart';

class LibraryScreen extends StatefulWidget {
  final LibraryService library;
  final PlaybackController playback;
  final PlaylistService playlistService;
  final VoidCallback onPlaylistsChanged;

  const LibraryScreen({
    super.key,
    required this.library,
    required this.playback,
    required this.playlistService,
    required this.onPlaylistsChanged,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddToPlaylistSheet(Track track) {
    final playlists = widget.playlistService.playlists;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  'Add "${track.title}" to playlist',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Divider(height: 1),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No playlists yet. Create one in the Playlist tab.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                )
              else
                ...playlists.map(
                  (playlist) => ListTile(
                    leading: const Icon(
                      Icons.queue_music,
                      color: AppColors.accent,
                    ),
                    title: Text(playlist.name),
                    subtitle: Text('${playlist.trackCount} tracks'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      try {
                        widget.playlistService.addTrack(playlist, track);
                        widget.onPlaylistsChanged();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added to "${playlist.name}"'),
                          ),
                        );
                      } on StateError catch (e) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.message)));
                      }
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracks = widget.library.searchTracks(_query);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _query = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search songs or artists...',
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.muted),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.blush,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: tracks.isEmpty
              ? const Center(
                  child: Text(
                    'No matching songs found',
                    style: TextStyle(color: AppColors.muted),
                  ),
                )
              : ListenableBuilder(
                  listenable: widget.playback,
                  builder: (context, _) {
                    final activeId = widget.playback.currentTrack?.id;
                    return ListView.separated(
                      itemCount: tracks.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.line),
                      itemBuilder: (context, index) {
                        final track = tracks[index];
                        final isActive = track.id == activeId;
                        return SongTile(
                          track: track,
                          isActive: isActive,
                          onTap: () => widget.playback.playQueue(
                            tracks,
                            startIndex: index,
                          ),
                          trailing: IconButton(
                            icon: Icon(
                              Icons.playlist_add,
                              color: isActive
                                  ? AppColors.accent
                                  : AppColors.muted,
                            ),
                            onPressed: () => _showAddToPlaylistSheet(track),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
