import '../model/play_log.dart';
import '../model/playlist.dart';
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

  Playlist generateDiscoverMix({required String playlistId}) {
    if (playlistId.trim().isEmpty) {
      throw ArgumentError('Playlist id cannot be empty.');
    }

    final mix = Playlist(id: playlistId, name: 'Discover Mix');
    final recent = getRecentlyPlayed();
    final Map<String, int> genreCounts = {};

    for (final log in recent) {
      final genre = log.track.genre.trim().toLowerCase();
      genreCounts[genre] = (genreCounts[genre] ?? 0) + 1;
    }

    String? favoriteGenre;
    int highestCount = 0;
    // In a tie, keep the genre encountered most recently.
    for (final genre in genreCounts.keys) {
      if (genreCounts[genre]! > highestCount) {
        favoriteGenre = genre;
        highestCount = genreCounts[genre]!;
      }
    }

    if (favoriteGenre == null) {
      return mix;
    }

    final playlistService = PlaylistService();
    final Set<String> addedIds = {};
    for (final track in library.tracks) {
      if (track.genre.trim().toLowerCase() == favoriteGenre &&
          addedIds.add(track.id)) {
        playlistService.addTrack(mix, track);
      }
    }

    return mix;
  }
}
