import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:just_audio/just_audio.dart';

class PlaybackController extends ChangeNotifier {
  final PlayerService playerService;
  final AudioPlayer _audioPlayer = AudioPlayer();

  PlaybackController({required this.playerService});

  Track? get currentTrack => playerService.currentTrack;
  bool get isPlaying => playerService.isPlaying;

  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    playerService.loadQueue(tracks, startIndex: startIndex);

    await _loadAndPlayCurrent();
  }

  Future<void> _loadAndPlayCurrent() async {
    final Track? track = playerService.currentTrack;
    if (track == null || track.audioAsset == null) return;

    playerService.play();
    notifyListeners(); // Update MiniPlayer right away

    await _audioPlayer.stop();
    await _audioPlayer.setAsset(track.audioAsset!);
    _audioPlayer.play();
  }

  void togglePause() async {
    if (currentTrack == null) return;

    if (isPlaying) {
      await _audioPlayer.pause();
      playerService.pause();
    } else {
      playerService.play();
      unawaited(_audioPlayer.play());
    }

    notifyListeners();
  }

  void previousTrack() async {
    final Track? previous = playerService.previous();

    if (previous == null) return;

    await _loadAndPlayCurrent();
  }

  void nextTrack() async {
    final Track? next = playerService.next();
    if (next == null) null;
    await _loadAndPlayCurrent();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
