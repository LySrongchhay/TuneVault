import 'package:flutter/material.dart';
import 'package:tune_vault/service/library_service.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';
import 'package:tune_vault/ui/widget/mini_player.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.libraryService,
    required this.playbackController,
  });

  final LibraryService libraryService;
  final PlaybackController playbackController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  NavTabs currentTab = NavTabs.library;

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
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false, 
        toolbarHeight: 60,
        titleSpacing: 20,

        title: const Text(
          'TuneVault',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.ink,
            letterSpacing: -0.8,
          ),
        ),
      ),
      body: switch (currentTab) {
        NavTabs.library => LibraryScreen(
          libraryService: widget.libraryService,
          playbackController: widget.playbackController,
        ),
        NavTabs.playlist => Playlist(),
        NavTabs.discover => Discover(),
      },
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(playbackController: widget.playbackController),
          BottomNavbar(
            currentTab: currentTab,
            onTap: (t) => onScreenChange(t),
          ),
        ],
      ),
    );
  }
}
