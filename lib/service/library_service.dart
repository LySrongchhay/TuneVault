import '../model/track.dart';

class LibraryService {
  final List<Track> _tracks = [];

  List<Track> get tracks {
    return List.from(_tracks);
  }

  void addTrack(Track track) {
    _tracks.add(track);
  }

  void loadTracks(List<Track> tracks) {
    _tracks.clear();
    _tracks.addAll(tracks);
  }

  void loadDefaultTracks() {
    const String base = 'lib/asset/yt2mp3-batch-9ffc357d';

    loadTracks([
      Track(
        id: 't1',
        title: 'Someday in the Rain',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 217,
        audioAsset: '$base/t1.mp3',
        coverAsset: '$base/covers/t1.jpg',
      ),
      Track(
        id: 't2',
        title: 'Fading in the Wind',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 244,
        audioAsset: '$base/t2.mp3',
        coverAsset: '$base/covers/t2.jpg',
      ),
      Track(
        id: 't3',
        title: 'A Lonely Road',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 263,
        audioAsset: '$base/t3.mp3',
        coverAsset: '$base/covers/t3.jpg',
      ),
      Track(
        id: 't4',
        title: 'Borrowed Time (ft. Roachy3)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 285,
        audioAsset: '$base/t4.mp3',
        coverAsset: '$base/covers/t4.jpg',
      ),
      Track(
        id: 't5',
        title: 'Unnoticed Goodbye (ft. M-Fatt)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 195,
        audioAsset: '$base/t5.mp3',
        coverAsset: '$base/covers/t5.jpg',
      ),
      Track(
        id: 't6',
        title: 'Not Enough (ft. VITO)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 214,
        audioAsset: '$base/t6.mp3',
        coverAsset: '$base/covers/t6.jpg',
      ),
      Track(
        id: 't7',
        title: 'Echo of You',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 278,
        audioAsset: '$base/t7.mp3',
        coverAsset: '$base/covers/t7.jpg',
      ),
      Track(
        id: 't8',
        title: 'សេកុង | SEKONG',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 273,
        audioAsset: '$base/t8.mp3',
        coverAsset: '$base/covers/t8.jpg',
      ),
      Track(
        id: 't9',
        title: 'SELF MADE',
        artistName: 'GMENGZ',
        genre: 'Hip-Hop',
        durationSec: 176,
        audioAsset: '$base/t9.mp3',
        coverAsset: '$base/covers/t9.jpg',
      ),
      Track(
        id: 't10',
        title: 'MOONLIGHT (ft. JADY)',
        artistName: 'GMENGZ, Jady',
        genre: 'Hip-Hop',
        durationSec: 207,
        audioAsset: '$base/t10.mp3',
        coverAsset: '$base/covers/t10.jpg',
      ),
      Track(
        id: 't11',
        title: 'U KNOW U KNOW',
        artistName: 'VannDa',
        genre: 'Hip-Hop',
        durationSec: 207,
        audioAsset: '$base/t11.mp3',
        coverAsset: '$base/covers/t11.jpg',
      ),
      Track(
        id: 't12',
        title: 'BUSINESS CLASS',
        artistName: 'VannDa',
        genre: 'Hip-Hop',
        durationSec: 213,
        audioAsset: '$base/t12.mp3',
        coverAsset: '$base/covers/t12.jpg',
      ),
      Track(
        id: 't13',
        title: 'luther',
        artistName: 'Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 178,
        audioAsset: '$base/t13.mp3',
        coverAsset: '$base/covers/t13.jpg',
      ),
      Track(
        id: 't14',
        title: 'tv off',
        artistName: 'Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 221,
        audioAsset: '$base/t14.mp3',
        coverAsset: '$base/covers/t14.jpg',
      ),
      Track(
        id: 't15',
        title: 'RATHER LIE',
        artistName: 'Playboi Carti & The Weeknd',
        genre: 'Hip-Hop',
        durationSec: 210,
        audioAsset: '$base/t15.mp3',
        coverAsset: '$base/covers/t15.jpg',
      ),
      Track(
        id: 't16',
        title: '2024',
        artistName: 'Playboi Carti',
        genre: 'Hip-Hop',
        durationSec: 209,
        audioAsset: '$base/t16.mp3',
        coverAsset: '$base/covers/t16.jpg',
      ),
      Track(
        id: 't17',
        title: 'Hong Kong (feat. 王菲季候風)',
        artistName: 'The Weeknd',
        genre: 'R&B',
        durationSec: 223,
        audioAsset: '$base/t17.mp3',
        coverAsset: '$base/covers/t17.jpg',
      ),
      Track(
        id: 't18',
        title: 'Die For You (Remix)',
        artistName: 'The Weeknd & Ariana Grande',
        genre: 'R&B',
        durationSec: 233,
        audioAsset: '$base/t18.mp3',
        coverAsset: '$base/covers/t18.jpg',
      ),
      Track(
        id: 't19',
        title: 'Timeless',
        artistName: 'The Weeknd & Playboi Carti',
        genre: 'R&B',
        durationSec: 256,
        audioAsset: '$base/t19.mp3',
        coverAsset: '$base/covers/t19.jpg',
      ),
      Track(
        id: 't20',
        title: 'Young Metro',
        artistName: 'Future, Metro Boomin & The Weeknd',
        genre: 'Hip-Hop',
        durationSec: 204,
        audioAsset: '$base/t20.mp3',
        coverAsset: '$base/covers/t20.jpg',
      ),
      Track(
        id: 't21',
        title: 'Like That',
        artistName: 'Future, Metro Boomin & Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 269,
        audioAsset: '$base/t21.mp3',
        coverAsset: '$base/covers/t21.jpg',
      ),
      Track(
        id: 't22',
        title: "Creepin'",
        artistName: 'Metro Boomin, The Weeknd & 21 Savage',
        genre: 'R&B',
        durationSec: 222,
        audioAsset: '$base/t22.mp3',
        coverAsset: '$base/covers/t22.jpg',
      ),
      Track(
        id: 't23',
        title: 'NOKIA',
        artistName: 'Drake',
        genre: 'Hip-Hop',
        durationSec: 265,
        audioAsset: '$base/t23.mp3',
        coverAsset: '$base/covers/t23.jpg',
      ),
      Track(
        id: 't24',
        title: 'WHAT DID I MISS',
        artistName: 'Drake',
        genre: 'Hip-Hop',
        durationSec: 243,
        audioAsset: '$base/t24.mp3',
        coverAsset: '$base/covers/t24.jpg',
      ),
      Track(
        id: 't25',
        title: 'Type Shit',
        artistName: 'Future, Metro Boomin, Travis Scott & Playboi Carti',
        genre: 'Hip-Hop',
        durationSec: 229,
        audioAsset: '$base/t25.mp3',
        coverAsset: '$base/covers/t25.jpg',
      ),
      Track(
        id: 't26',
        title: 'Unforgettable',
        artistName: 'French Montana & Swae Lee',
        genre: 'Hip-Hop',
        durationSec: 234,
        audioAsset: '$base/t26.mp3',
        coverAsset: '$base/covers/t26.jpg',
      ),
      Track(
        id: 't27',
        title: 'ROXANNE',
        artistName: 'Arizona Zervas',
        genre: 'Pop',
        durationSec: 170,
        audioAsset: '$base/t27.mp3',
        coverAsset: '$base/covers/t27.jpg',
      ),
      Track(
        id: 't28',
        title: 'What Makes You Beautiful',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 207,
        audioAsset: '$base/t28.mp3',
        coverAsset: '$base/covers/t28.jpg',
      ),
      Track(
        id: 't29',
        title: 'Story of My Life',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 248,
        audioAsset: '$base/t29.mp3',
        coverAsset: '$base/covers/t29.jpg',
      ),
      Track(
        id: 't30',
        title: 'Perfect',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 229,
        audioAsset: '$base/t30.mp3',
        coverAsset: '$base/covers/t30.jpg',
      ),
      Track(
        id: 't31',
        title: 'SOMEBODY LOVES ME',
        artistName: 'PARTYNEXTDOOR & Drake',
        genre: 'R&B',
        durationSec: 183,
        audioAsset: '$base/t31.mp3',
        coverAsset: '$base/covers/t31.jpg',
      ),
      Track(
        id: 't32',
        title: 'COME N GO',
        artistName: 'Yeat',
        genre: 'Hip-Hop',
        durationSec: 200,
        audioAsset: '$base/t32.mp3',
        coverAsset: '$base/covers/t32.jpg',
      ),
      Track(
        id: 't33',
        title: 'Not You Too (ft. Chris Brown)',
        artistName: 'Drake',
        genre: 'R&B',
        durationSec: 271,
        audioAsset: '$base/t33.mp3',
        coverAsset: '$base/covers/t33.jpg',
      ),
      Track(
        id: 't34',
        title: 'Solo',
        artistName: 'Future',
        genre: 'Hip-Hop',
        durationSec: 268,
        audioAsset: '$base/t34.mp3',
        coverAsset: '$base/covers/t34.jpg',
      ),
      Track(
        id: 't35',
        title: 'ALL MINE',
        artistName: 'Brent Faiyaz',
        genre: 'R&B',
        durationSec: 216,
        audioAsset: '$base/t35.mp3',
        coverAsset: '$base/covers/t35.jpg',
      ),
      Track(
        id: 't36',
        title: 'Gravity (ft. Tyler, The Creator)',
        artistName: 'Brent Faiyaz',
        genre: 'R&B',
        durationSec: 221,
        audioAsset: '$base/t36.mp3',
        coverAsset: '$base/covers/t36.jpg',
      ),
      Track(
        id: 't37',
        title: 'All The Way Live',
        artistName: 'Metro Boomin, Future & Lil Uzi Vert',
        genre: 'Hip-Hop',
        durationSec: 245,
        audioAsset: '$base/t37.mp3',
        coverAsset: '$base/covers/t37.jpg',
      ),
      Track(
        id: 't38',
        title: 'Self Love',
        artistName: 'Metro Boomin & Coi Leray',
        genre: 'Pop',
        durationSec: 189,
        audioAsset: '$base/t38.mp3',
        coverAsset: '$base/covers/t38.jpg',
      ),
      Track(
        id: 't39',
        title: 'Sunflower',
        artistName: 'Post Malone & Swae Lee',
        genre: 'Pop',
        durationSec: 162,
        audioAsset: '$base/t39.mp3',
        coverAsset: '$base/covers/t39.jpg',
      ),
      Track(
        id: 't40',
        title: 'Congratulations (ft. Quavo)',
        artistName: 'Post Malone',
        genre: 'Hip-Hop',
        durationSec: 227,
        audioAsset: '$base/t40.mp3',
        coverAsset: '$base/covers/t40.jpg',
      ),
      Track(
        id: 't41',
        title: 'Circles',
        artistName: 'Post Malone',
        genre: 'Pop',
        durationSec: 226,
        audioAsset: '$base/t41.mp3',
        coverAsset: '$base/covers/t41.jpg',
      ),
      Track(
        id: 't42',
        title: 'Broken Toy (ft. Tep Piseth Remix)',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 259,
        audioAsset: '$base/t42.mp3',
        coverAsset: '$base/covers/t42.jpg',
      ),
      Track(
        id: 't43',
        title: 'ខ្យល់ត្រជាក់',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 252,
        audioAsset: '$base/t43.mp3',
        coverAsset: '$base/covers/t43.jpg',
      ),
      Track(
        id: 't44',
        title: 'បងក្រ (feat. YCN Rakhie)',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 298,
        audioAsset: '$base/t44.mp3',
        coverAsset: '$base/covers/t44.jpg',
      ),
      Track(
        id: 't45',
        title: 'Lost (Remix)',
        artistName: 'Jady (ft. Meezy24k & YCN Tomie)',
        genre: 'Hip-Hop',
        durationSec: 181,
        audioAsset: '$base/t45.mp3',
        coverAsset: '$base/covers/t45.jpg',
      ),
      Track(
        id: 't46',
        title: 'Ocean Breeze',
        artistName: 'All3rgy (ft. Monetrey Ek)',
        genre: 'Cambodian Indie',
        durationSec: 160,
        audioAsset: '$base/t46.mp3',
        coverAsset: '$base/covers/t46.jpg',
      ),
      Track(
        id: 't47',
        title: 'Stay With Me',
        artistName: 'Thol Sophiti',
        genre: 'Pop',
        durationSec: 238,
        audioAsset: '$base/t47.mp3',
        coverAsset: '$base/covers/t47.jpg',
      ),
      Track(
        id: 't48',
        title: 'Waiting For Love',
        artistName: 'Avicii',
        genre: 'Electronic',
        durationSec: 230,
        audioAsset: '$base/t48.mp3',
        coverAsset: '$base/covers/t48.jpg',
      ),
      Track(
        id: 't49',
        title: 'Blinding Lights',
        artistName: 'The Weeknd',
        genre: 'Pop',
        durationSec: 202,
        audioAsset: '$base/t49.mp3',
        coverAsset: '$base/covers/t49.jpg',
      ),
      Track(
        id: 't50',
        title: 'Dusk Till Dawn (ft. Sia)',
        artistName: 'ZAYN',
        genre: 'Pop',
        durationSec: 337,
        audioAsset: '$base/t50.mp3',
        coverAsset: '$base/covers/t50.jpg',
      ),
    ]);
  }

  List<Track> searchTracks(String query) {
    final String cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) {
      return List.from(_tracks);
    }
    final List<Track> results = [];
    for (final track in _tracks) {
      final String title = track.title.toLowerCase();
      final String artist = (track.artistName ?? '').toLowerCase();
      final String album = (track.albumTitle ?? '').toLowerCase();
      if (title.contains(cleanQuery) ||
          artist.contains(cleanQuery) ||
          album.contains(cleanQuery)) {
        results.add(track);
      }
    }
    return results;
  }

  bool validateImport(String filepath) {
    final String cleanPath = filepath.trim().toLowerCase();

    if (cleanPath.isEmpty || !cleanPath.endsWith('.mp3')) {
      return false;
    }

    for (final track in _tracks) {
      if (track.localFilePath != null) {
        final String existing = track.localFilePath!.trim().toLowerCase();
        if (existing == cleanPath) {
          return false;
        }
      }
    }

    return true;
  }
}
