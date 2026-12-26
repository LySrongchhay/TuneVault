import 'dart:math';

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

  test('no history returns an empty recent list but still builds a mix', () {
    expect(discover.getRecentlyPlayed(), isEmpty);
    final mix = discover.generateDiscoverMix(
      playlistId: 'mix',
      random: Random(0),
    );
    expect(mix.tracks.length, 3);
    expect(mix.tracks.toSet(), {rock, pop, otherRock});
  });

  test('recent plays are sorted by time, newest first', () {
    history.logPlay(track: rock, secondsPlayed: 60);
    history.logPlay(track: pop, secondsPlayed: 30);
    history.logs[0].playedAt = DateTime(2026, 12, 2);
    history.logs[1].playedAt = DateTime(2026, 12, 1);

    expect(discover.getRecentlyPlayed().map((log) => log.track), [rock, pop]);
  });

  test('mix avoids duplicate tracks and preserves sequential positions', () {
    library.addTrack(rock);

    final mix = discover.generateDiscoverMix(
      playlistId: 'mix',
      random: Random(42),
    );

    expect(mix.tracks.length, 3);
    expect(mix.tracks.toSet(), {rock, pop, otherRock});
    expect(mix.entries.map((entry) => entry.position), [1, 2, 3]);
  });

  test('mix respects the limit parameter', () {
    final mix = discover.generateDiscoverMix(
      playlistId: 'mix',
      limit: 2,
      random: Random(7),
    );

    expect(mix.tracks.length, 2);
    expect(mix.entries.map((entry) => entry.position), [1, 2]);
  });

  test('empty library returns an empty mix', () {
    final emptyLibrary = LibraryService();
    final emptyDiscover = DiscoverService(
      history: history,
      library: emptyLibrary,
    );

    expect(emptyDiscover.generateDiscoverMix(playlistId: 'mix').isEmpty, isTrue);
  });

  test('unique recent tracks deduplicates by track id, newest first', () {
    history.logPlay(track: rock, secondsPlayed: 30);
    history.logs.last.playedAt = DateTime(2026, 12, 1);
    history.logPlay(track: pop, secondsPlayed: 30);
    history.logs.last.playedAt = DateTime(2026, 12, 2);
    history.logPlay(track: rock, secondsPlayed: 45);
    history.logs.last.playedAt = DateTime(2026, 12, 3);
    history.logPlay(track: rock, secondsPlayed: 60);
    history.logs.last.playedAt = DateTime(2026, 12, 4);

    expect(discover.getUniqueRecentTracks(), [rock, pop]);
    expect(discover.getRecentlyPlayed().length, 4);
  });

  test('rejects an empty playlist id', () {
    expect(
      () => discover.generateDiscoverMix(playlistId: ' '),
      throwsArgumentError,
    );
  });
}
