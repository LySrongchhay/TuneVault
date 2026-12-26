import 'package:flutter/material.dart';
import 'package:tune_vault/service/discover_service.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/service/playlist_service.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';
import 'package:tune_vault/ui/widget/mini_player.dart';

class HomeShell extends StatefulWidget {
  final LibraryService libraryService;
  final PlaylistService playlistService;
  final DiscoverService discoverService;
  final PlaybackController playbackController;
  final ValueNotifier<int> playlistsRevision;
  final VoidCallback onPlaylistsChanged;

  const HomeShell({
    super.key,
    required this.libraryService,
    required this.playlistService,
    required this.discoverService,
    required this.playbackController,
    required this.playlistsRevision,
    required this.onPlaylistsChanged,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  NavTabs _currentTab = NavTabs.library;

  void _onTabSelected(NavTabs tab) {
    if (tab == _currentTab) return;
    setState(() {
      _currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: IndexedStack(
        index: _currentTab.index,
        children: [
          LibraryScreen(
            libraryService: widget.libraryService,
            playbackController: widget.playbackController,
          ),
          PlaylistScreen(
            libraryService: widget.libraryService,
            playlistService: widget.playlistService,
            playback: widget.playbackController,
            revision: widget.playlistsRevision,
            onPlaylistsChanged: widget.onPlaylistsChanged,
          ),
          DiscoverScreen(
            discoverService: widget.discoverService,
            playback: widget.playbackController,
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(playbackController: widget.playbackController),
          BottomNavbar(
            currentTab: _currentTab,
            onTap: _onTabSelected,
          ),
        ],
      ),
    );
  }
}
