import 'package:test/test.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/library_service.dart';

void main() {
  final rock = Track(id: '1', title: 'Numb', genre: 'Rock');
  final pop = Track(id: '2', title: 'Shape of You', genre: 'Pop');
  final otherRock = Track(id: '3', title: 'Another song', genre: 'rock');
  late HistoryService history;
  late LibraryService library;
  late DiscoverService discover;

  setUp(() {
    history = HistoryService();
    library = LibraryService();
    library.loadTracks([rock, pop, otherRock]);
    discover = DiscoverService(history: history, library: library);
  });

  test('no history returns an empty recent list and mix', () {
    expect(discover.getRecentlyPlayed(), isEmpty);
    expect(discover.generateDiscoverMix(playlistId: 'mix').isEmpty, isTrue);
  });

  test('recent plays are sorted by time, newest first', () {
    history.logPlay(track: rock, secondsPlayed: 60);
    history.logPlay(track: pop, secondsPlayed: 30);
    history.logs[0].playedAt = DateTime(2026, 12, 2);
    history.logs[1].playedAt = DateTime(2026, 12, 1);

    expect(discover.getRecentlyPlayed().map((log) => log.track), [rock, pop]);
  });

  test('mix uses the most played genre and avoids duplicate tracks', () {
    history.logPlay(track: rock, secondsPlayed: 60);
    history.logPlay(track: rock, secondsPlayed: 30);
    history.logPlay(track: pop, secondsPlayed: 30);
    library.addTrack(rock);

    final mix = discover.generateDiscoverMix(playlistId: 'mix');

    expect(mix.tracks, [rock, otherRock]);
    expect(mix.entries.map((entry) => entry.position), [1, 2]);
  });

  test('only the latest 20 plays influence the mix', () {
    for (int i = 0; i < 21; i++) {
      history.logPlay(track: rock, secondsPlayed: 60);
      history.logs.last.playedAt = DateTime(2026, 1, 1, 0, i);
    }
    for (int i = 0; i < 20; i++) {
      history.logPlay(track: pop, secondsPlayed: 60);
      history.logs.last.playedAt = DateTime(2026, 1, 2, 0, i);
    }

    expect(discover.getRecentlyPlayed().length, 20);
    expect(discover.generateDiscoverMix(playlistId: 'mix').tracks, [pop]);
  });

  test('a genre tie favors the most recent genre', () {
    history.logPlay(track: rock, secondsPlayed: 60);
    history.logs.last.playedAt = DateTime(2026, 1, 1);
    history.logPlay(track: pop, secondsPlayed: 60);
    history.logs.last.playedAt = DateTime(2026, 1, 2);

    expect(discover.generateDiscoverMix(playlistId: 'mix').tracks, [pop]);
  });

  test('rejects an empty playlist id', () {
    expect(
      () => discover.generateDiscoverMix(playlistId: ' '),
      throwsArgumentError,
    );
  });
}
