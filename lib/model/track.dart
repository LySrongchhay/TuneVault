class Track {
  final String id;
  final String title;
  final int durationSec;
  final String genre;
  final String? artistName;
  final String? albumTitle;
  final String? coverAsset;
  final String? audioAsset;
  final String? localFilePath;

  Track({
    required this.id,
    required this.title,
    this.durationSec = 0,
    this.genre = 'Unknown',
    this.artistName,
    this.albumTitle,
    this.audioAsset,
    this.localFilePath,
    this.coverAsset,
  });

  bool get isImported {
    return localFilePath != null;
  }

  String? get sourcePath {
    if (isImported) {
      return localFilePath;
    }
    return audioAsset;
  }

  @override
  String toString() {
    return 'Track(id: $id, title: $title, genre: $genre, isImported: $isImported)';
  }
}
