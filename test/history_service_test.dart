import 'package:test/test.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/history_service.dart';

void main() {
  final track = Track(id: '1', title: 'Numb');

  test('records separate listening events for the same song', () {
    final history = HistoryService();
    history.logPlay(track: track, secondsPlayed: 60);
    history.logPlay(track: track, secondsPlayed: 30);

    expect(history.logs.length, 2);
    expect(history.logs.first.track, track);
    expect(history.logs.first.secondsPlayed, 60);
    expect(history.logs.first.id == history.logs.last.id, isFalse);
    expect(() => history.logs.clear(), throwsUnsupportedError);
  });

  test('negative seconds are rejected without adding a log', () {
    final history = HistoryService();

    expect(
      () => history.logPlay(track: track, secondsPlayed: -1),
      throwsArgumentError,
    );
    expect(history.logs, isEmpty);
  });
}
