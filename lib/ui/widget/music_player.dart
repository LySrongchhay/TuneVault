import 'package:flutter/material.dart' hide RepeatMode;
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class MusicPlayer extends StatelessWidget {
  final PlaybackController playback;

  const MusicPlayer({super.key, required this.playback});

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  IconData _repeatIcon(RepeatMode mode) {
    return switch (mode) {
      RepeatMode.one => Icons.repeat_one,
      RepeatMode.all => Icons.repeat,
      RepeatMode.off => Icons.repeat,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playback,
      builder: (context, _) {
        final track = playback.currentTrack;
        if (track == null) {
          return const Center(
            child: Text(
              'No track selected',
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
          );
        }

        final totalSec = playback.duration.inSeconds.toDouble();
        final maxSec = totalSec > 0 ? totalSec : 1.0;
        final currentSec = playback.position.inSeconds.toDouble().clamp(
          0.0,
          maxSec,
        );

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.keyboard_arrow_down),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Expanded(
                      child: Text(
                        'Now Playing',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: track.coverAsset != null
                      ? Image.asset(
                          track.coverAsset!,
                          width: 260,
                          height: 260,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackArt(),
                        )
                      : _fallbackArt(),
                ),
                const SizedBox(height: 28),
                Text(
                  track.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  track.artistName ?? 'Unknown Artist',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: AppColors.muted),
                ),
                if (playback.errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    playback.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 24),
                Slider(
                  activeColor: AppColors.accent,
                  inactiveColor: AppColors.rose,
                  min: 0.0,
                  max: maxSec,
                  value: currentSec,
                  onChanged: (value) {
                    playback.seek(Duration(seconds: value.toInt()));
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(playback.position),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      Text(
                        _formatDuration(playback.duration),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.shuffle,
                        color: playback.isShuffled
                            ? AppColors.accent
                            : AppColors.muted,
                      ),
                      onPressed: playback.toggleShuffle,
                    ),
                    IconButton(
                      iconSize: 36,
                      icon: const Icon(
                        Icons.skip_previous,
                        color: AppColors.ink,
                      ),
                      onPressed: playback.previous,
                    ),
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.accent,
                      child: IconButton(
                        iconSize: 34,
                        color: AppColors.white,
                        icon: Icon(
                          playback.isPlaying ? Icons.pause : Icons.play_arrow,
                        ),
                        onPressed: playback.togglePlayPause,
                      ),
                    ),
                    IconButton(
                      iconSize: 36,
                      icon: const Icon(Icons.skip_next, color: AppColors.ink),
                      onPressed: playback.next,
                    ),
                    IconButton(
                      icon: Icon(
                        _repeatIcon(playback.repeatMode),
                        color: playback.repeatMode == RepeatMode.off
                            ? AppColors.muted
                            : AppColors.accent,
                      ),
                      onPressed: playback.cycleRepeatMode,
                    ),
                  ],
                ),
                const Spacer(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _fallbackArt() {
    return Container(
      width: 260,
      height: 260,
      color: AppColors.rose,
      child: const Icon(Icons.music_note, size: 80, color: AppColors.accent),
    );
  }
}
