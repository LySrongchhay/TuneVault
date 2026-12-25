import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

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
              ListTile(
                leading: const Icon(Icons.music_note, color: AppColors.accent),
                title: Text(
                  mixTracks[i].title,
                  style: TextStyle(
                    color: mixTracks[i].id == activeId
                        ? AppColors.accent
                        : AppColors.ink,
                    fontWeight: mixTracks[i].id == activeId
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  '${mixTracks[i].artistName ?? 'Unknown Artist'} • ${mixTracks[i].genre}',
                ),
                onTap: () => playback.playQueue(mixTracks, startIndex: i),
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
              ListTile(
                leading: const Icon(Icons.history, color: AppColors.accent),
                title: Text(
                  recentLogs[i].track.title,
                  style: TextStyle(
                    color: recentLogs[i].track.id == activeId
                        ? AppColors.accent
                        : AppColors.ink,
                    fontWeight: recentLogs[i].track.id == activeId
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  '${recentLogs[i].track.artistName ?? 'Unknown Artist'} • ${recentLogs[i].track.genre}',
                ),
                onTap: () => playback.playQueue(recentQueue, startIndex: i),
              ),
          ],
        );
      },
    );
  }
}
