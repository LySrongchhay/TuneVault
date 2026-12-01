import 'package:test/test.dart';
import 'package:tune_vault/model/track.dart';
import 'package:tune_vault/service/player_service.dart';

void main() {
  final track1 = Track(id: '1', title: 'Song One');
  final track2 = Track(id: '2', title: 'Song Two');
  final track3 = Track(id: '3', title: 'Song Three');

  group('play and pause', () {
    test('play and pause are safe without a loaded track', () {
      final player = PlayerService();

      expect(player.isPlaying, isFalse);
      player.play();
      expect(player.isPlaying, isFalse);
      player.pause();
      expect(player.isPlaying, isFalse);
    });

    test('pauses and resumes without changing the selected track', () {
      final player = PlayerService();
      player.loadQueue([track1, track2], startIndex: 1);

      expect(player.isPlaying, isFalse);
      player.play();
      expect(player.isPlaying, isTrue);
      player.pause();
      expect(player.isPlaying, isFalse);
      expect(player.currentTrack, track2);
      player.play();
      expect(player.isPlaying, isTrue);
      expect(player.currentTrack, track2);
    });

    test('loading a new or empty queue resets playback state', () {
      final player = PlayerService();
      player.loadQueue([track1]);
      player.play();

      player.loadQueue([track2]);
      expect(player.isPlaying, isFalse);
      expect(player.currentTrack, track2);

      player.play();
      player.loadQueue([]);
      expect(player.isPlaying, isFalse);
      expect(player.currentTrack, isNull);
    });

    test('moving between tracks preserves playing or paused state', () {
      final player = PlayerService();
      player.loadQueue([track1, track2]);
      player.play();

      player.next();
      expect(player.isPlaying, isTrue);
      player.pause();
      player.previous();
      expect(player.isPlaying, isFalse);
    });
  });

  // --- next() tests ---

  test('Moving to the next song in the queue', () {
    final player = PlayerService();
    player.loadQueue([track1, track2, track3]);

    final nextTrack = player.next();

    expect(nextTrack, track2);
    expect(player.currentTrack, track2);
  });

  test('Moving to the previous song in the queue', () {
    final player = PlayerService();
    player.loadQueue([track1, track2, track3]);
    player.next();
    final previousTrack = player.previous();

    expect(previousTrack, track1);
    expect(player.currentTrack, track1);
  });

  test('Using next with repeat one (the same song plays again)', () {
    final player = PlayerService();
    player.loadQueue([track1, track2, track3]);
    player.setRepeatMode(RepeatMode.one);

    final nextTrack = player.next();

    expect(nextTrack, track1);
    expect(player.currentTrack, track1);
  });

  test(
    'Using next on the last song with repeat on (back to the first song)',
    () {
      final player = PlayerService();
      player.loadQueue([track1, track2, track3], startIndex: 2);
      player.setRepeatMode(RepeatMode.all);

      final nextTrack = player.next();

      expect(nextTrack, track1);
      expect(player.currentTrack, track1);
    },
  );

  test('Using next on the last song with repeat off (playback stops)', () {
    final player = PlayerService();
    player.loadQueue([track1, track2, track3], startIndex: 2);
    player.setRepeatMode(RepeatMode.off);

    player.play();

    final nextTrack = player.next();

    expect(nextTrack, null);
    expect(player.isPlaying, isFalse);
  });

  // --- toggleShuffle() tests ---

  test('Shuffling a queue (same songs, no duplicates, none lost)', () {
    final player = PlayerService();
    player.loadQueue([track1, track2, track3]);

    player.toggleShuffle();

    expect(player.isShuffled, true);
    expect(player.queue.length, 3);
    expect(player.queue.contains(track1), true);
    expect(player.queue.contains(track2), true);
    expect(player.queue.contains(track3), true);
  });

  test(
    'Turning shuffle off (original order restored, current song unchanged)',
    () {
      final player = PlayerService();
      player.loadQueue([
        track1,
        track2,
        track3,
      ], startIndex: 1); // playing track2

      player.toggleShuffle(); // turn shuffle ON
      player.toggleShuffle(); // turn shuffle OFF

      expect(player.isShuffled, false);
      expect(player.queue, [track1, track2, track3]);
      expect(player.currentTrack, track2);
    },
  );
}
