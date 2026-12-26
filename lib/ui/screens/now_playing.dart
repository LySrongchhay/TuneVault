import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/services.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

class NowPlayingScreen extends StatefulWidget {
  final PlaybackController playbackController;

  const NowPlayingScreen({super.key, required this.playbackController});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  late final VoidCallback stopListening;

  @override
  void initState() {
    super.initState();
    final controller = widget.playbackController;
    position = controller.position;
    duration = controller.duration ?? Duration.zero;

    final positionListener = controller.positionStream.listen((newPosition) {
      setState(() {
        position = newPosition;
      });
    });

    final durationListener = controller.durationStream.listen((newDuration) {
      setState(() {
        duration = newDuration ?? Duration.zero;
      });
    });

    stopListening = () {
      positionListener.cancel();
      durationListener.cancel();
    };
  }

  Future<void> handleSeek(double seconds) async {
    try {
      await widget.playbackController.seek(Duration(seconds: seconds.toInt()));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not change song position')),
      );
    }
  }

   String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = duration.inSeconds.toDouble();
    final currentSeconds = position.inSeconds.toDouble();

    return DecoratedBox(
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
              AppColors.blush.withValues(alpha: 0.75),
              AppColors.white,
            ),
            AppColors.white,
          ],
          stops: const [0.0, 0.55, 0.88],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          title: const Text('Now Playing'),
          centerTitle: true,
        ),

        body: Center(
          child: ListenableBuilder(
            listenable: widget.playbackController,
          
            builder: (context, _) {
              final track = widget.playbackController.currentTrack;
          
              if (track == null) {
                return const Center(child: Text('Choose a song first'));
              }
          
              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(left: 24 , right: 24),
          
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
          
                    children: [
                      // Album artwork
                      Padding(
                        padding:  EdgeInsets.only(left: 15 , right: 15 ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                        
                          child: AspectRatio(
                            aspectRatio: 1,
                        
                            child: track.coverAsset == null
                                ? _fallbackCover()
                                : Image.asset(
                                    track.coverAsset!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => _fallbackCover(),
                                  ),
                          ),
                        ),
                      ),
          
                      const SizedBox(height: 24),
          
                      Padding(
                        padding:  EdgeInsets.only(left: 15 , right: 15 ),
                        child: Text(
                          track.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
          
                      const SizedBox(height: 6),
          
                      Padding(
                         padding:  EdgeInsets.only(left: 15 , right: 15 ),
                        child: Text(
                          track.artistName ?? 'Unknown Artist',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
          
                      const SizedBox(height: 24),
          
                      Slider(
                        min: 0,
                        max: totalSeconds,
                        value: currentSeconds.clamp(0.0, totalSeconds).toDouble(),
                        onChanged: totalSeconds > 0 ? handleSeek : null,
                        activeColor: AppColors.pink,
                        inactiveColor: AppColors.rose.withValues(alpha: 0.65),
                      ),
                  
                      Padding(
                        padding:  EdgeInsets.only(left: 15 , right: 15 ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(formatDuration(position)) , 
                            Text(formatDuration(duration))
                          ],
                        ),
                      ),
          
                      const SizedBox(height: 24),
          
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          
                        children: [
                          IconButton(
                            tooltip: widget.playbackController.isShuffled
                                ? 'Turn shuffle off'
                                : 'Turn shuffle on',
                            onPressed: widget.playbackController.toggleShuffle,
                            icon: const Icon(Icons.shuffle),
                            color: widget.playbackController.isShuffled
                                ? AppColors.accent
                                : AppColors.muted,
                          ),
          
                          IconButton(
                            tooltip: 'Previous',
                            onPressed: widget.playbackController.previousTrack,
                            icon: const Icon(Icons.skip_previous),
                          ),
          
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.rose.withValues(alpha: 0.65),
                                  spreadRadius: 6,
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: IconButton.filled(
                              tooltip: widget.playbackController.isPlaying
                                  ? 'Pause'
                                  : 'Play',
                              onPressed: widget.playbackController.togglePause,
                              iconSize: 36,
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.pink,
                                foregroundColor: AppColors.ink,
                              ),
                              icon: Icon(
                                widget.playbackController.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                            ),
                          ),
          
                          IconButton(
                            tooltip: 'Next',
                            onPressed: widget.playbackController.nextTrack,
                            icon: const Icon(Icons.skip_next),
                          ),
          
                          IconButton(
                            tooltip:
                                'Repeat ${widget.playbackController.repeatMode.name}',
                            onPressed: widget.playbackController.cycleRepeatMode,
                            icon: Icon(
                              widget.playbackController.repeatMode == RepeatMode.one
                                  ? Icons.repeat_one
                                  : Icons.repeat,
                            ),
                            color:
                                widget.playbackController.repeatMode ==
                                    RepeatMode.off
                                ? AppColors.muted
                                : AppColors.accent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _fallbackCover() {
    return Container(
      color: AppColors.blush,
      child: const Icon(
        Icons.music_note_rounded,
        size: 80,
        color: AppColors.accent,
      ),
    );
  }
}
