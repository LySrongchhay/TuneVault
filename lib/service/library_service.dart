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

  /// Seeds the library directly from the [Track] model without reading JSON.
  void loadDefaultTracks() {
    const base = 'lib/asset/yt2mp3-batch-9ffc357d';
    loadTracks([
      Track(
        id: 't1',
        title: 'Someday in the Rain',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 217,
        audioAsset: '$base/Mann Doss - Someday in the rain (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Someday in the rain (Audio).jpg',
      ),
      Track(
        id: 't2',
        title: 'Fading in the Wind',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 244,
        audioAsset: '$base/Mann Doss - Fading in the wind (Official Music Video).mp3',
        coverAsset: '$base/covers/Mann Doss - Fading in the wind (Official Music Video).jpg',
      ),
      Track(
        id: 't3',
        title: 'A Lonely Road',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 263,
        audioAsset: '$base/Mann Doss - A Lonely road (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - A Lonely road (Audio).jpg',
      ),
      Track(
        id: 't4',
        title: 'Borrowed Time (ft. Roachy3)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 285,
        audioAsset: '$base/Mann Doss - Borrowed time ft. Roachy3 (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Borrowed time ft. Roachy3 (Audio).jpg',
      ),
      Track(
        id: 't5',
        title: 'Unnoticed Goodbye (ft. M-Fatt)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 195,
        audioAsset: '$base/Mann Doss - Unnoticed Goodbye ft. M-Fatt (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Unnoticed Goodbye ft. M-Fatt (Audio).jpg',
      ),
      Track(
        id: 't6',
        title: 'Not Enough (ft. VITO)',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 214,
        audioAsset: '$base/Mann Doss - Not enough ft. VITO (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Not enough ft. VITO (Audio).jpg',
      ),
      Track(
        id: 't7',
        title: 'Echo of You',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 278,
        audioAsset: '$base/Mann Doss - Echo of you (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - Echo of you (Audio).jpg',
      ),
      Track(
        id: 't8',
        title: 'សេកុង | SEKONG',
        artistName: 'Mann Doss',
        genre: 'Cambodian Indie',
        durationSec: 273,
        audioAsset: '$base/Mann Doss - សកង SEKONG (Audio).mp3',
        coverAsset: '$base/covers/Mann Doss - សកង SEKONG (Audio).jpg',
      ),
      Track(
        id: 't9',
        title: 'SELF MADE',
        artistName: 'GMENGZ',
        genre: 'Hip-Hop',
        durationSec: 176,
        audioAsset: '$base/GMENGZ - SELF MADE (OFFICIAL VISUALIZER).mp3',
        coverAsset: '$base/covers/GMENGZ - SELF MADE (OFFICIAL VISUALIZER).jpg',
      ),
      Track(
        id: 't10',
        title: 'MOONLIGHT (ft. JADY)',
        artistName: 'GMENGZ, Jady',
        genre: 'Hip-Hop',
        durationSec: 207,
        audioAsset: '$base/GMENGZ - MOONLIGHT ft JADY ( OFFICIAL VIDEO ).mp3',
        coverAsset: '$base/covers/GMENGZ - MOONLIGHT ft JADY ( OFFICIAL VIDEO ).jpg',
      ),
      Track(
        id: 't11',
        title: 'U KNOW U KNOW',
        artistName: 'VannDa',
        genre: 'Hip-Hop',
        durationSec: 207,
        audioAsset: '$base/VANNDA - U KNOW U KNOW (OFFICIAL AUDIO).mp3',
        coverAsset: '$base/covers/VANNDA - U KNOW U KNOW (OFFICIAL AUDIO).jpg',
      ),
      Track(
        id: 't12',
        title: 'BUSINESS CLASS',
        artistName: 'VannDa',
        genre: 'Hip-Hop',
        durationSec: 213,
        audioAsset: '$base/VANNDA - BUSINESS CLASS (OFFICIAL AUDIO).mp3',
        coverAsset: '$base/covers/VANNDA - BUSINESS CLASS (OFFICIAL AUDIO).jpg',
      ),
      Track(
        id: 't13',
        title: 'luther',
        artistName: 'Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 178,
        audioAsset: '$base/Kendrick Lamar - luther (Official Audio).mp3',
        coverAsset: '$base/covers/Kendrick Lamar - luther (Official Audio).jpg',
      ),
      Track(
        id: 't14',
        title: 'tv off',
        artistName: 'Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 221,
        audioAsset: '$base/Kendrick Lamar - tv off (Official Audio).mp3',
        coverAsset: '$base/covers/Kendrick Lamar - tv off (Official Audio).jpg',
      ),
      Track(
        id: 't15',
        title: 'RATHER LIE',
        artistName: 'Playboi Carti & The Weeknd',
        genre: 'Hip-Hop',
        durationSec: 210,
        audioAsset: '$base/Playboi Carti The Weeknd - RATHER LIE (Official Audio).mp3',
        coverAsset: '$base/covers/Playboi Carti The Weeknd - RATHER LIE (Official Audio).jpg',
      ),
      Track(
        id: 't16',
        title: '2024',
        artistName: 'Playboi Carti',
        genre: 'Hip-Hop',
        durationSec: 209,
        audioAsset: '$base/2024 prod. ojivolta earlonthebeat and Kanye West.mp3',
        coverAsset: '$base/covers/2024 prod. ojivolta earlonthebeat and Kanye West.jpg',
      ),
      Track(
        id: 't17',
        title: 'Hong Kong (feat. 王菲季候風)',
        artistName: 'The Weeknd',
        genre: 'R&B',
        durationSec: 223,
        audioAsset: '$base/The Weeknd - Hong Kong (feat. 王菲季候風) (Official Music Video).mp3',
        coverAsset: '$base/covers/The Weeknd - Hong Kong (feat. 王菲季候風) (Official Music Video).jpg',
      ),
      Track(
        id: 't18',
        title: 'Die For You (Remix)',
        artistName: 'The Weeknd & Ariana Grande',
        genre: 'R&B',
        durationSec: 233,
        audioAsset: '$base/The Weeknd Ariana Grande - Die For You (Remix Lyric Video).mp3',
        coverAsset: '$base/covers/The Weeknd Ariana Grande - Die For You (Remix Lyric Video).jpg',
      ),
      Track(
        id: 't19',
        title: 'Timeless',
        artistName: 'The Weeknd & Playboi Carti',
        genre: 'R&B',
        durationSec: 256,
        audioAsset: '$base/The Weeknd Playboi Carti - Timeless (Official Lyric Video).mp3',
        coverAsset: '$base/covers/The Weeknd Playboi Carti - Timeless (Official Lyric Video).jpg',
      ),
      Track(
        id: 't20',
        title: 'Young Metro',
        artistName: 'Future, Metro Boomin & The Weeknd',
        genre: 'Hip-Hop',
        durationSec: 204,
        audioAsset: '$base/Future Metro Boomin The Weeknd - Young Metro (Official Music Video).mp3',
        coverAsset: '$base/covers/Future Metro Boomin The Weeknd - Young Metro (Official Music Video).jpg',
      ),
      Track(
        id: 't21',
        title: 'Like That',
        artistName: 'Future, Metro Boomin & Kendrick Lamar',
        genre: 'Hip-Hop',
        durationSec: 269,
        audioAsset: '$base/Future Metro Boomin Kendrick Lamar - Like That (Official Audio).mp3',
        coverAsset: '$base/covers/Future Metro Boomin Kendrick Lamar - Like That (Official Audio).jpg',
      ),
      Track(
        id: 't22',
        title: "Creepin'",
        artistName: 'Metro Boomin, The Weeknd & 21 Savage',
        genre: 'R&B',
        durationSec: 222,
        audioAsset: '$base/Metro Boomin The Weeknd 21 Savage - Creepin (Visualizer).mp3',
        coverAsset: '$base/covers/Metro Boomin The Weeknd 21 Savage - Creepin (Visualizer).jpg',
      ),
      Track(
        id: 't23',
        title: 'NOKIA',
        artistName: 'Drake',
        genre: 'Hip-Hop',
        durationSec: 265,
        audioAsset: '$base/Drake - NOKIA (Official Music Video).mp3',
        coverAsset: '$base/covers/Drake - NOKIA (Official Music Video).jpg',
      ),
      Track(
        id: 't24',
        title: 'WHAT DID I MISS',
        artistName: 'Drake',
        genre: 'Hip-Hop',
        durationSec: 243,
        audioAsset: '$base/DRAKE - WHAT DID I MISS.mp3',
        coverAsset: '$base/covers/DRAKE - WHAT DID I MISS.jpg',
      ),
      Track(
        id: 't25',
        title: 'Type Shit',
        artistName: 'Future, Metro Boomin, Travis Scott & Playboi Carti',
        genre: 'Hip-Hop',
        durationSec: 229,
        audioAsset: '$base/Future Metro Boomin Travis Scott Playboi Carti - Type Shit (Official Video).mp3',
        coverAsset: '$base/covers/Future Metro Boomin Travis Scott Playboi Carti - Type Shit (Official Video).jpg',
      ),
      Track(
        id: 't26',
        title: 'Unforgettable',
        artistName: 'French Montana & Swae Lee',
        genre: 'Hip-Hop',
        durationSec: 234,
        audioAsset: '$base/Unforgettable.mp3',
        coverAsset: '$base/covers/Unforgettable.jpg',
      ),
      Track(
        id: 't27',
        title: 'ROXANNE',
        artistName: 'Arizona Zervas',
        genre: 'Pop',
        durationSec: 170,
        audioAsset: '$base/Arizona Zervas - ROXANNE (Official Video).mp3',
        coverAsset: '$base/covers/Arizona Zervas - ROXANNE (Official Video).jpg',
      ),
      Track(
        id: 't28',
        title: 'What Makes You Beautiful',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 207,
        audioAsset: '$base/One Direction - What Makes You Beautiful (Official 4K Video).mp3',
        coverAsset: '$base/covers/One Direction - What Makes You Beautiful (Official 4K Video).jpg',
      ),
      Track(
        id: 't29',
        title: 'Story of My Life',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 248,
        audioAsset: '$base/One Direction - Story of My Life.mp3',
        coverAsset: '$base/covers/One Direction - Story of My Life.jpg',
      ),
      Track(
        id: 't30',
        title: 'Perfect',
        artistName: 'One Direction',
        genre: 'Pop',
        durationSec: 229,
        audioAsset: '$base/One Direction - Perfect (Official Video).mp3',
        coverAsset: '$base/covers/One Direction - Perfect (Official Video).jpg',
      ),
      Track(
        id: 't31',
        title: 'SOMEBODY LOVES ME',
        artistName: 'PARTYNEXTDOOR & Drake',
        genre: 'R&B',
        durationSec: 183,
        audioAsset: '$base/PARTYNEXTDOOR Drake - SOMEBODY LOVES ME.mp3',
        coverAsset: '$base/covers/PARTYNEXTDOOR Drake - SOMEBODY LOVES ME.jpg',
      ),
      Track(
        id: 't32',
        title: 'COME N GO',
        artistName: 'Yeat',
        genre: 'Hip-Hop',
        durationSec: 200,
        audioAsset: '$base/Yeat - COME N GO (Official Music Video).mp3',
        coverAsset: '$base/covers/Yeat - COME N GO (Official Music Video).jpg',
      ),
      Track(
        id: 't33',
        title: 'Not You Too (ft. Chris Brown)',
        artistName: 'Drake',
        genre: 'R&B',
        durationSec: 271,
        audioAsset: '$base/Drake - Not You Too (Audio) ft. Chris Brown.mp3',
        coverAsset: '$base/covers/Drake - Not You Too (Audio) ft. Chris Brown.jpg',
      ),
      Track(
        id: 't34',
        title: 'Solo',
        artistName: 'Future',
        genre: 'Hip-Hop',
        durationSec: 268,
        audioAsset: '$base/Future - Solo (Official Audio).mp3',
        coverAsset: '$base/covers/Future - Solo (Official Audio).jpg',
      ),
      Track(
        id: 't35',
        title: 'ALL MINE',
        artistName: 'Brent Faiyaz',
        genre: 'R&B',
        durationSec: 216,
        audioAsset: '$base/Brent Faiyaz - ALL MINE [Official Audio].mp3',
        coverAsset: '$base/covers/Brent Faiyaz - ALL MINE [Official Audio].jpg',
      ),
      Track(
        id: 't36',
        title: 'Gravity (ft. Tyler, The Creator)',
        artistName: 'Brent Faiyaz',
        genre: 'R&B',
        durationSec: 221,
        audioAsset: '$base/Brent Faiyaz Feat Tyler The Creator Gravity (Audio).mp3',
        coverAsset: '$base/covers/Brent Faiyaz Feat Tyler The Creator Gravity (Audio).jpg',
      ),
      Track(
        id: 't37',
        title: 'All The Way Live',
        artistName: 'Metro Boomin, Future & Lil Uzi Vert',
        genre: 'Hip-Hop',
        durationSec: 245,
        audioAsset: '$base/All The Way Live (Spider-Man Across the Spider-Verse).mp3',
        coverAsset: '$base/covers/All The Way Live (Spider-Man Across the Spider-Verse).jpg',
      ),
      Track(
        id: 't38',
        title: 'Self Love',
        artistName: 'Metro Boomin & Coi Leray',
        genre: 'Pop',
        durationSec: 189,
        audioAsset: '$base/Self Love (Spider-Man Across the Spider-Verse).mp3',
        coverAsset: '$base/covers/Self Love (Spider-Man Across the Spider-Verse).jpg',
      ),
      Track(
        id: 't39',
        title: 'Sunflower',
        artistName: 'Post Malone & Swae Lee',
        genre: 'Pop',
        durationSec: 162,
        audioAsset: '$base/Post Malone Swae Lee - Sunflower (Spider-Man Into the Spider-Verse).mp3',
        coverAsset: '$base/covers/Post Malone Swae Lee - Sunflower (Spider-Man Into the Spider-Verse).jpg',
      ),
      Track(
        id: 't40',
        title: 'Congratulations (ft. Quavo)',
        artistName: 'Post Malone',
        genre: 'Hip-Hop',
        durationSec: 227,
        audioAsset: '$base/Post Malone - Congratulations (Official Music Video) ft. Quavo.mp3',
        coverAsset: '$base/covers/Post Malone - Congratulations (Official Music Video) ft. Quavo.jpg',
      ),
      Track(
        id: 't41',
        title: 'Circles',
        artistName: 'Post Malone',
        genre: 'Pop',
        durationSec: 226,
        audioAsset: '$base/Post Malone - Circles.mp3',
        coverAsset: '$base/covers/Post Malone - Circles.jpg',
      ),
      Track(
        id: 't42',
        title: 'Broken Toy (ft. Tep Piseth Remix)',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 259,
        audioAsset: '$base/Tena - Broken Toy ft Tep Piseth Remix.mp3',
        coverAsset: '$base/covers/Tena - Broken Toy ft Tep Piseth Remix.jpg',
      ),
      Track(
        id: 't43',
        title: 'ខ្យល់ត្រជាក់',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 252,
        audioAsset: '$base/Tena - ខយលតរជក.mp3',
        coverAsset: '$base/covers/Tena - ខយលតរជក.jpg',
      ),
      Track(
        id: 't44',
        title: 'បងក្រ (feat. YCN Rakhie)',
        artistName: 'Tena Khimphun',
        genre: 'Cambodian Indie',
        durationSec: 298,
        audioAsset: '$base/Tena - បងករ Feat. YCN Rakhie.mp3',
        coverAsset: '$base/covers/Tena - បងករ Feat. YCN Rakhie.jpg',
      ),
      Track(
        id: 't45',
        title: 'Lost (Remix)',
        artistName: 'Jady (ft. Meezy24k & YCN Tomie)',
        genre: 'Hip-Hop',
        durationSec: 181,
        audioAsset: '$base/Jady - Lost (Remix) ft. Meezy24k YCN Tomie [ OFFICIAL MUSIC VIDEO ].mp3',
        coverAsset: '$base/covers/Jady - Lost (Remix) ft. Meezy24k YCN Tomie [ OFFICIAL MUSIC VIDEO ].jpg',
      ),
      Track(
        id: 't46',
        title: 'Ocean Breeze',
        artistName: 'All3rgy (ft. Monetrey Ek)',
        genre: 'Cambodian Indie',
        durationSec: 160,
        audioAsset: '$base/All3rgy Ft. Monetrey Ek - Ocean Breeze [Official Lyrics Video].mp3',
        coverAsset: '$base/covers/All3rgy Ft. Monetrey Ek - Ocean Breeze [Official Lyrics Video].jpg',
      ),
      Track(
        id: 't47',
        title: 'Stay With Me',
        artistName: 'Thol Sophiti',
        genre: 'Pop',
        durationSec: 238,
        audioAsset: '$base/Stay with me Thol Sophiti.mp3',
        coverAsset: '$base/covers/Stay with me Thol Sophiti.jpg',
      ),
      Track(
        id: 't48',
        title: 'Waiting For Love',
        artistName: 'Avicii',
        genre: 'Electronic',
        durationSec: 230,
        audioAsset: '$base/Avicii - Waiting For Love.mp3',
        coverAsset: '$base/covers/Avicii - Waiting For Love.jpg',
      ),
      Track(
        id: 't49',
        title: 'Blinding Lights',
        artistName: 'The Weeknd',
        genre: 'Pop',
        durationSec: 202,
        audioAsset: '$base/Blinding Lights.mp3',
        coverAsset: '$base/covers/Blinding Lights.jpg',
      ),
      Track(
        id: 't50',
        title: 'Dusk Till Dawn (ft. Sia)',
        artistName: 'ZAYN',
        genre: 'Pop',
        durationSec: 337,
        audioAsset: '$base/ZAYN - Dusk Till Dawn (Official Video) ft. Sia.mp3',
        coverAsset: '$base/covers/ZAYN - Dusk Till Dawn (Official Video) ft. Sia.jpg',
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
