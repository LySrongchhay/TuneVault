import 'package:tune_vault/model/playlist.dart';
import 'package:tune_vault/model/playlist_entry.dart';
import 'package:tune_vault/model/track.dart';

const int notInTheList = -999;

class PlaylistService {
  final List<Playlist> _playlists = [];

  List<Playlist> get playlists => _playlists.toList();

  Playlist createPlaylist({
    required String id,
    required String name,
    String? coverAsset,
  }) {
    final String cleanId = id.trim();
    final String cleanName = name.trim();

    if (cleanId.isEmpty) {
      throw ArgumentError("Playlist id cannot be empty");
    }
    if (cleanName.isEmpty) {
      throw ArgumentError("Playlist name cannot be empty");
    }

    for (final existing in _playlists) {
      if (existing.id == cleanId) {
        throw StateError('Playlist with id "$cleanId" already exists.');
      }
      if (existing.name.toLowerCase() == cleanName.toLowerCase()) {
        throw StateError('Playlist "$cleanName" already exists.');
      }
    }

    final Playlist newPlaylist = Playlist(
      id: cleanId,
      name: cleanName,
      coverAsset: coverAsset,
    );
    _playlists.add(newPlaylist);
    return newPlaylist;
  }

  void deletePlaylist({required String playlistId}) {
    int indexToRemove = notInTheList;

    playlistId = playlistId.trim();
    if (playlistId.isEmpty) {
      throw ArgumentError("The playlist id cannot be empty");
    }
    for (int i = 0; i < _playlists.length; i++) {
      if (_playlists[i].id == playlistId) {
        indexToRemove = i;
        break;
      }
    }

    if (indexToRemove == notInTheList) {
      throw StateError('Playlist "$playlistId" was not found.');
    }

    _playlists[indexToRemove].entries.clear();
    _playlists.removeAt(indexToRemove);
  }

  void addTrack(Playlist playlist, Track track) {
    for (final entry in playlist.entries) {
      if (entry.track.id == track.id) {
        throw StateError('Track "${track.title}" is already in the playlist.');
      }
    }

    final int nextPosition = playlist.entries.length + 1;
    final PlaylistEntry newEntry = PlaylistEntry(
      track: track,
      position: nextPosition,
    );

    playlist.entries.add(newEntry);
  }

  void removeTrack(Playlist playlist, Track track) {
    int indexToRemove = notInTheList;
    for (int i = 0; i < playlist.entries.length; i++) {
      if (playlist.entries[i].track.id == track.id) {
        indexToRemove = i;
        break;
      }
    }

    if (indexToRemove == notInTheList) {
      throw StateError('The Track "${track.title}" is not in the playlist.');
    }

    playlist.entries.removeAt(indexToRemove);
    _reindexPositions(playlist);
  }

  /// Uses 1-based positions (`1..playlist.entries.length`); converts to 0-based
  /// list indexes internally.
  void moveTrack(Playlist playlist, int fromIndex, int toIndex) {
    final entries = playlist.entries;

    if (fromIndex < 0 || fromIndex >= entries.length) {
      throw RangeError("Invalid Index");
    }
    if (toIndex < 0 || toIndex >= entries.length) {
      throw RangeError('Invalid toIndex');
    }

    if (fromIndex == toIndex) return;

    final entry = entries.removeAt(fromIndex);
    entries.insert(toIndex, entry);

    _reindexPositions(playlist);
  }

  void _reindexPositions(Playlist playlist) {
    for (int i = 0; i < playlist.entries.length; i++) {
      playlist.entries[i].position = i + 1;
    }
  }
}
