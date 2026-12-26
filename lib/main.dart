import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/home_shell.dart';
import 'package:tune_vault/ui/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TuneVaultApp());
}

class TuneVaultApp extends StatefulWidget {
  const TuneVaultApp({super.key});

  @override
  State<TuneVaultApp> createState() => _TuneVaultAppState();
}

class _TuneVaultAppState extends State<TuneVaultApp> {
  late final LibraryService libraryService;
  late final PlaylistService playlistService;
  late final HistoryService historyService;
  late final DiscoverService discoverService;
  late final PlayerService playerService;
  late final PlaybackController playbackController;
  final ValueNotifier<int> playlistsRevision = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    libraryService = LibraryService();
    libraryService.loadDefaultTracks();
    playlistService = PlaylistService();
    playlistService.loadDefaultPlaylists(libraryService.tracks);
    historyService = HistoryService();
    discoverService = DiscoverService(
      history: historyService,
      library: libraryService,
    );
    playerService = PlayerService();
    playbackController = PlaybackController(
      playerService: playerService,
      historyService: historyService,
    );
  }

  void _notifyPlaylistsChanged() {
    playlistsRevision.value++;
  }

  @override
  void dispose() {
    playbackController.dispose();
    playlistsRevision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const MaterialScrollBehavior().copyWith(overscroll: false),
      home: HomeShell(
        libraryService: libraryService,
        playlistService: playlistService,
        discoverService: discoverService,
        playbackController: playbackController,
        playlistsRevision: playlistsRevision,
        onPlaylistsChanged: _notifyPlaylistsChanged,
      ),
    );
  }
}
