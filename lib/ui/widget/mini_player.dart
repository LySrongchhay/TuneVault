import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/screens/now_playing.dart';

class MiniPlayer extends StatelessWidget {
  final PlaybackController playbackController;
  const MiniPlayer({super.key, required this.playbackController});


  void onMiniplayerPressed(BuildContext context){
    Navigator.push(context, MaterialPageRoute(builder: (context)=> NowPlayingScreen(playbackController: playbackController)));

  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playbackController,
      builder: (context, _) {
        final track = playbackController.currentTrack;

        if (track == null) {
          return SizedBox.shrink();
        }

        return GestureDetector(
          onTap: ()=> onMiniplayerPressed(context) ,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            padding: const EdgeInsets.all(8),
          
            decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: BorderRadius.circular(16),
            ),
          
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
          
                  child: SizedBox(
                    width: 44,
                    height: 44,
          
                    child: Image.asset(track.coverAsset!, fit: BoxFit.cover),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      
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
          
                      const SizedBox(height: 2),
          
                      Text(
                        track.artistName ?? 'Unknown Artist',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
          
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
          
                Row(
                  children: [
                    IconButton(
                      onPressed: playbackController.previousTrack,
                      icon: Icon(
                        Icons.skip_previous_outlined,
                        color: AppColors.ink,
                        size: 24,
                      ),
                    ),
                    IconButton(
                      onPressed: playbackController.togglePause,
                      icon: playbackController.isPlaying
                          ? Icon(Icons.pause, color: AppColors.ink, size: 24)
                          : Icon(
                              Icons.play_arrow_rounded,
                              color: AppColors.ink,
                              size: 24,
                            ),
                    ),
                    IconButton(
                      onPressed: playbackController.nextTrack,
                      icon: Icon(
                        Icons.skip_next_outlined,
                        color: AppColors.ink,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
