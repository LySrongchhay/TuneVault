import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';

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