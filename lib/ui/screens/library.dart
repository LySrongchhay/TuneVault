import 'package:flutter/material.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class LibraryScreen extends StatefulWidget {
  final LibraryService libraryService;
  final PlaybackController playbackController;

  const LibraryScreen({
    super.key,
    required this.libraryService,
    required this.playbackController,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String query = '';

  // Helper: turns 217 seconds into "3:37".
  String _formatDuration(int seconds) {
    if (seconds <= 0) return '';
    final int minutes = seconds ~/ 60;
    final int remSeconds = seconds % 60;
    final String secText = remSeconds.toString().padLeft(2, '0');
    return '$minutes:$secText';
  }

  // Helper: simple icon box when a song has no cover image.
  Widget _fallbackCover() {
    return Container(
      width: 48,
      height: 48,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, color: AppColors.blush),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<Track> tracks = widget.libraryService.searchTracks(query);

    // Rebuilds automatically when the active song changes.
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              AppColors.rose.withValues(alpha: 0.8),
              AppColors.white,
            ),
            Color.alphaBlend(
              AppColors.blush.withValues(alpha: 0.7),
              AppColors.white,
            ),
            AppColors.white,
          ],
          stops: const [0.0, 0.16, 0.34],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 15,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TuneVault', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 2),
                Text(
                  'OFFLINE MUSIC LIBRARY',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

          TextField(
            cursorColor: AppColors.accent,
            onChanged: (value) {
              setState(() {
                query = value;
              });
            },
            decoration: InputDecoration(
              hintText: "Search song or Artist",
              hintStyle: const TextStyle(color: AppColors.muted),
              prefixIcon: const Icon(Icons.search, color: AppColors.muted),
              filled: true,
              fillColor: AppColors.white.withValues(alpha: 0.9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.rose),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.rose),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(color: AppColors.pink, width: 1.5),
              ),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Songs',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                  letterSpacing: -0.8,
                ),
              ),
              Text(
                widget.libraryService.tracks.length.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),

          Expanded(
            child: ListenableBuilder(
              listenable: widget.playbackController,
              builder: (context, _) {
                if (tracks.isEmpty) {
                  return const Center(
                    child: Text(
                      'No songs found',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }

                final String? activeId =
                    widget.playbackController.currentTrack?.id;

                return Padding(
                  padding: const EdgeInsets.all(5),
                  child: ListView.separated(
                    itemCount: tracks.length,
                    separatorBuilder: (_, _) {
                      return const SizedBox(height: 2);
                    },
                    itemBuilder: (context, index) {
                      final Track track = tracks[index];
                      final bool isActive = track.id == activeId;
                      final bool isPlaying =
                          isActive && widget.playbackController.isPlaying;
                      final String durationText = _formatDuration(
                        track.durationSec,
                      );
                      final String artistText =
                          track.artistName ?? 'Unknown Artist';

                      return Material(
                        // Background color of the song
                        color: isActive ? AppColors.blush : Colors.transparent,

                        // Rounded corners
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,

                        child: ListTile(
                          // Space inside the tile
                          contentPadding: const EdgeInsets.only(
                            left: 10,
                            right: 10,
                          ),

                          // Space between cover and title
                          horizontalTitleGap: 10,

                          // Make the tile more compact
                          visualDensity: const VisualDensity(vertical: -2),

                          // Play song when tapped
                          onTap: () {
                            widget.playbackController.playQueue(
                              tracks,
                              startIndex: index,
                            );
                          },

                          // SONG COVER
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),

                            child: SizedBox(
                              width: 44,
                              height: 44,

                              child: track.coverAsset != null
                                  ? Image.asset(
                                      track.coverAsset!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          _fallbackCover(),
                                    )
                                  : _fallbackCover(),
                            ),
                          ),

                          // SONG TITLE
                          title: Row(
                            children: [
                              // Show icon only when playing
                              if (isPlaying)
                                const Icon(
                                  Icons.equalizer_rounded,
                                  color: AppColors.accent,
                                  size: 18,
                                  semanticLabel: 'Now playing',
                                ),

                              // Space between icon and title
                              if (isPlaying) const SizedBox(width: 5),
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,

                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),

                          // ARTIST NAME
                          subtitle: Text(
                            artistText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),

                          // DURATION AND THREE DOTS
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Text(
                                durationText,

                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      ),
    ),
    );
  }
}
