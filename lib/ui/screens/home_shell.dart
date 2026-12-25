import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';

class HomeShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  // final PlaybackController playbackController;

  const HomeShell({
    super.key,
    required this.navigationShell,
    // required this.playbackController,
  });

  @override
  Widget build(BuildContext context) {
    final currentTab = NavTabs.values[navigationShell.currentIndex];
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text(
          "TuneVault",
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(child: navigationShell),
          // MiniMusicPlayer(playback: playbackController),
        ],
      ),
      bottomNavigationBar: BottomNavbar(
        currentTab: currentTab,
        onTap: (tab) => navigationShell.goBranch(
          tab.index,
          initialLocation: tab.index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
