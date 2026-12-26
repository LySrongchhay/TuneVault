import 'dart:math';

import '../model/play_log.dart';
import '../model/playlist.dart';
import '../model/track.dart';
import 'history_service.dart';
import 'library_service.dart';
import 'playlist_service.dart';

class DiscoverService {
  final HistoryService history;
  final LibraryService library;

  DiscoverService({required this.history, required this.library});

  List<PlayLog> getRecentlyPlayed() {
    final recent = history.logs.reversed.toList();
    recent.sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return recent.take(20).toList();
  }

  List<Track> getUniqueRecentTracks({int limit = 20}) {
    final recent = history.logs.reversed.toList();
    recent.sort((a, b) => b.playedAt.compareTo(a.playedAt));

    final seenIds = <String>{};
    return recent
        .map((log) => log.track)
        .where((track) => seenIds.add(track.id))
        .take(limit)
        .toList();
  }

  Playlist generateDiscoverMix({
    required String playlistId,
    int limit = 20,
    Random? random,
  }) {
    if (playlistId.trim().isEmpty) {
      throw ArgumentError('Playlist id cannot be empty.');
    }

    final mix = Playlist(id: playlistId, name: 'Discover Mix');
    final Set<String> seenIds = {};
    final uniqueTracks = library.tracks
        .where((track) => seenIds.add(track.id))
        .toList();

    uniqueTracks.shuffle(random);

    final playlistService = PlaylistService();
    for (final track in uniqueTracks.take(limit)) {
      playlistService.addTrack(mix, track);
    }

    return mix;
  }
}
