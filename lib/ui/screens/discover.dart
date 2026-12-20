import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/music_tile.dart';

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
        final activeId = playback.currentTrack?.id;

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
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (mixTracks.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'Keep listening to generate recommendations.',
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else
              ...List.generate(mixTracks.length, (index) {
                final track = mixTracks[index];
                return SongTile(
                  track: track,
                  isActive: track.id == activeId,
                  onTap: () =>
                      playback.playPlaylist(discoverMix, startIndex: index),
                );
              }),
            const Divider(height: 24, color: AppColors.line),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Text(
                'Recently Played',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            ...List.generate(recentLogs.length, (index) {
              final track = recentLogs[index].track;
              return SongTile(
                track: track,
                isActive: track.id == activeId,
                onTap: () =>
                    playback.playQueue(recentQueue, startIndex: index),
              );
            }),
          ],
        );
      },
    );
  }
}
