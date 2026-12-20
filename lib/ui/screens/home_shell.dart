import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/history_service.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/player_service.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';
import 'package:tune_vault/ui/widget/mini_music_player.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  NavTabs currentTab = NavTabs.library;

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
    libraryService = LibraryService()..loadDefaultTracks();
    playlistService = PlaylistService();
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

  @override
  void dispose() {
    playbackController.dispose();
    playlistsRevision.dispose();
    super.dispose();
  }

  void _notifyPlaylistsChanged() {
    playlistsRevision.value++;
  }

  void onScreenChange(NavTabs tab) {
    setState(() {
      currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          'TuneVault',
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: currentTab.index,
              children: [
                LibraryScreen(
                  library: libraryService,
                  playback: playbackController,
                  playlistService: playlistService,
                  onPlaylistsChanged: _notifyPlaylistsChanged,
                ),
                PlaylistScreen(
                  playlistService: playlistService,
                  playback: playbackController,
                  revision: playlistsRevision,
                  onPlaylistsChanged: _notifyPlaylistsChanged,
                ),
                DiscoverScreen(
                  discoverService: discoverService,
                  playback: playbackController,
                ),
              ],
            ),
          ),
          MiniMusicPlayer(playback: playbackController),
        ],
      ),
      bottomNavigationBar: BottomNavbar(
        currentTab: currentTab,
        onTap: onScreenChange,
      ),
    );
  }
}
