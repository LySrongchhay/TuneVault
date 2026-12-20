import 'package:flutter/material.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/music_player.dart';

class MiniMusicPlayer extends StatelessWidget {
  final PlaybackController playback;

  const MiniMusicPlayer({super.key, required this.playback});

  void _openFullPlayer(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.9,
        child: MusicPlayer(playback: playback),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final track = playback.currentTrack;
        if (track == null) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
          child: Card(
            elevation: 2,
            margin: EdgeInsets.zero,
            color: AppColors.rose,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              onTap: () => _openFullPlayer(context),
              contentPadding: const EdgeInsets.only(left: 10, right: 4),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: track.coverAsset != null
                    ? Image.asset(
                        track.coverAsset!,
                        width: 46,
                        height: 46,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _fallbackCover(),
                      )
                    : _fallbackCover(),
              ),
              title: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                playback.errorMessage ?? (track.artistName ?? 'Unknown Artist'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: playback.errorMessage != null
                      ? Colors.red
                      : AppColors.muted,
                  fontSize: 12,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous, color: AppColors.ink),
                    onPressed: playback.previous,
                  ),
                  IconButton(
                    icon: Icon(
                      playback.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppColors.accent,
                    ),
                    onPressed: playback.togglePlayPause,
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_next, color: AppColors.ink),
                    onPressed: playback.next,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _fallbackCover() {
    return Container(
      width: 46,
      height: 46,
      color: AppColors.blush,
      child: const Icon(Icons.music_note, color: AppColors.accent),
    );
  }
}
