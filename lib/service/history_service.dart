import '../model/play_log.dart';
import '../model/track.dart';

class HistoryService {
  final List<PlayLog> _logs = [];

  List<PlayLog> get logs => List.unmodifiable(_logs);

  void logPlay({required Track track, required int secondsPlayed}) {
    if (secondsPlayed < 0) {
      throw ArgumentError('Seconds played cannot be negative.');
    }

    _logs.add(
      PlayLog(
        id: 'play-${_logs.length + 1}',
        track: track,
        secondsPlayed: secondsPlayed,
      ),
    );
  }
}
