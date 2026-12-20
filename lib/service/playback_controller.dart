import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/asset_file_loader.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/player_service.dart';

/// Bridges the pure-Dart [PlayerService] and [HistoryService] with a single
/// shared `just_audio` [AudioPlayer], notifying UI listeners on every change.
class PlaybackController extends ChangeNotifier {
  final PlayerService playerService;
  final HistoryService historyService;
  final AudioPlayer _audioPlayer;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _errorMessage;
  int _loadToken = 0;

  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration?> _durationSub;
  late final StreamSubscription<PlayerState> _stateSub;
  bool _isDisposed = false;

  PlaybackController({
    required this.playerService,
    required this.historyService,
    AudioPlayer? audioPlayer,
  }) : _audioPlayer = audioPlayer ?? AudioPlayer() {
    _positionSub = _audioPlayer.positionStream.listen((pos) {
      _position = pos;
      _safeNotify();
    });

    _durationSub = _audioPlayer.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        _safeNotify();
      }
    });

    _stateSub = _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        unawaited(_handleTrackCompleted());
      } else {
        _safeNotify();
      }
    });
  }

  Track? get currentTrack => playerService.currentTrack;
  List<Track> get queue => playerService.queue;
  bool get isPlaying => playerService.isPlaying;
  bool get isShuffled => playerService.isShuffled;
  RepeatMode get repeatMode => playerService.repeatMode;
  Duration get position => _position;
  Duration get duration {
    if (_duration > Duration.zero) {
      return _duration;
    }
    final fallbackSec = currentTrack?.durationSec ?? 0;
    return Duration(seconds: fallbackSec);
  }

  String? get errorMessage => _errorMessage;

  Future<void> playPlaylist(Playlist playlist, {int startIndex = 0}) async {
    await playQueue(playlist.tracks, startIndex: startIndex);
  }

  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    playerService.loadQueue(tracks, startIndex: startIndex);
    final track = playerService.currentTrack;
    if (track == null) {
      _loadToken++;
      await _audioPlayer.stop();
      _position = Duration.zero;
      _duration = Duration.zero;
      _errorMessage = null;
      _safeNotify();
      return;
    }
    await _loadAndPlay(track);
  }

  Future<void> togglePlayPause() async {
    final track = playerService.currentTrack;
    if (track == null) return;

    if (playerService.isPlaying) {
      playerService.pause();
      _safeNotify();
      await _audioPlayer.pause();
    } else if (_errorMessage != null ||
        _audioPlayer.processingState == ProcessingState.idle) {
      await _loadAndPlay(track);
    } else {
      playerService.play();
      _safeNotify();
      await _audioPlayer.play();
    }
  }

  Future<void> seek(Duration target) async {
    final maxDuration = duration;
    Duration clamped = target;
    if (clamped < Duration.zero) {
      clamped = Duration.zero;
    } else if (maxDuration > Duration.zero && clamped > maxDuration) {
      clamped = maxDuration;
    }
    _position = clamped;
    _safeNotify();
    await _audioPlayer.seek(clamped);
  }

  Future<void> next() async {
    final nextTrack = playerService.next();
    if (nextTrack == null) {
      _loadToken++;
      await _audioPlayer.stop();
      _position = Duration.zero;
      _safeNotify();
      return;
    }
    await _loadAndPlay(nextTrack, autoPlay: playerService.isPlaying);
  }

  Future<void> previous() async {
    if (_position > const Duration(seconds: 3)) {
      await seek(Duration.zero);
      return;
    }
    final prevTrack = playerService.previous();
    if (prevTrack == null) {
      await seek(Duration.zero);
      return;
    }
    await _loadAndPlay(prevTrack, autoPlay: playerService.isPlaying);
  }

  void toggleShuffle() {
    playerService.toggleShuffle();
    _safeNotify();
  }

  void cycleRepeatMode() {
    final nextMode = switch (playerService.repeatMode) {
      RepeatMode.off => RepeatMode.all,
      RepeatMode.all => RepeatMode.one,
      RepeatMode.one => RepeatMode.off,
    };
    playerService.setRepeatMode(nextMode);
    _safeNotify();
  }

  Future<void> _handleTrackCompleted() async {
    if (playerService.repeatMode == RepeatMode.one) {
      await _audioPlayer.seek(Duration.zero);
      _position = Duration.zero;
      _safeNotify();
      unawaited(_audioPlayer.play());
      return;
    }

    final nextTrack = playerService.next();
    if (nextTrack == null) {
      _loadToken++;
      _position = Duration.zero;
      await _audioPlayer.stop();
      _safeNotify();
      return;
    }
    await _loadAndPlay(nextTrack);
  }

  String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.m4a') || lower.endsWith('.mp4')) return 'audio/mp4';
    if (lower.endsWith('.wav')) return 'audio/wav';
    if (lower.endsWith('.ogg')) return 'audio/ogg';
    if (lower.endsWith('.aac')) return 'audio/aac';
    return 'audio/mpeg';
  }

  Future<void> _loadAndPlay(Track track, {bool autoPlay = true}) async {
    final int token = ++_loadToken;
    _position = Duration.zero;
    _duration = Duration(seconds: track.durationSec);
    _errorMessage = null;

    if (autoPlay) {
      playerService.play();
    }
    _safeNotify();

    try {
      // Stop the currently playing source first so switching tracks never
      // leaves the previous track audible if loading fails or is interrupted.
      await _audioPlayer.stop();
      if (_isDisposed || token != _loadToken) return;

      final path = track.sourcePath;
      if (path == null || path.trim().isEmpty) {
        throw StateError('Track "${track.title}" has no audio source.');
      }

      if (track.isImported) {
        await _audioPlayer.setFilePath(path);
      } else if (kIsWeb) {
        final data = await rootBundle.load(path);
        if (_isDisposed || token != _loadToken) return;
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final dataUri = Uri.dataFromBytes(
          bytes,
          mimeType: _mimeTypeForPath(path),
        );
        await _audioPlayer.setUrl(dataUri.toString());
      } else {
        final localPath = await extractAssetToTempFile(path);
        if (_isDisposed || token != _loadToken) return;
        await _audioPlayer.setFilePath(localPath);
      }

      if (_isDisposed || token != _loadToken) return;

      historyService.logPlay(track: track, secondsPlayed: 0);
      _safeNotify();

      if (autoPlay) {
        // Don't block future track switches on play() (which stays open on web
        // until the track pauses or completes).
        unawaited(
          _audioPlayer.play().catchError((Object e) {
            if (token == _loadToken && !_isDisposed) {
              debugPrint('PlaybackController play error for "${track.title}": $e');
              playerService.pause();
              _errorMessage = 'Could not play "${track.title}"';
              _safeNotify();
            }
          }),
        );
      }
    } on PlayerInterruptedException {
      // Expected when the user switches tracks while loading.
    } catch (e) {
      if (_isDisposed || token != _loadToken) return;
      debugPrint('PlaybackController load error for "${track.title}": $e');
      await _audioPlayer.stop();
      playerService.pause();
      _errorMessage = 'Could not play "${track.title}"';
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _loadToken++;
    _positionSub.cancel();
    _durationSub.cancel();
    _stateSub.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
