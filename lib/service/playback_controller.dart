import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' hide RepeatMode;
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:just_audio/just_audio.dart';

class PlaybackController extends ChangeNotifier {
  final PlayerService playerService;
  final HistoryService? historyService;
  final AudioPlayer _audioPlayer = AudioPlayer();

  PlaybackController({required this.playerService, this.historyService});
  PlaybackController({required this.playerService}) {
    _audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        nextTrack();
      }
    });
  }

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
    historyService?.logPlay(track: track, secondsPlayed: 0);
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
    if (next == null) {
      await _audioPlayer.pause();
      notifyListeners();
      return;
    }
    ;
    await _loadAndPlayCurrent();
  }

  Duration get position => _audioPlayer.position;
  Duration? get duration => _audioPlayer.duration;
  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  bool get isShuffled => playerService.isShuffled;
  RepeatMode get repeatMode => playerService.repeatMode;

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void toggleShuffle() {
    playerService.toggleShuffle();
    notifyListeners();
  }

  void cycleRepeatMode() {
    switch (repeatMode) {
      case RepeatMode.off:
        playerService.setRepeatMode(RepeatMode.all);
        break;
      case RepeatMode.all:
        playerService.setRepeatMode(RepeatMode.one);
        break;
      case RepeatMode.one:
        playerService.setRepeatMode(RepeatMode.off);
        break;
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}
