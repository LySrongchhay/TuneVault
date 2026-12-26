import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';
import 'package:tune_vault/ui/widget/mini_player.dart';

class HomeShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final PlaybackController playbackController;

  const HomeShell({
    super.key,
    required this.navigationShell,
    required this.playbackController,
  });

  @override
  Widget build(BuildContext context) {
    final currentTab = NavTabs.values[navigationShell.currentIndex];
    return Scaffold(
      backgroundColor: AppColors.white,
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(playbackController: playbackController),
          BottomNavbar(
            currentTab: currentTab,
            onTap: (tab) => navigationShell.goBranch(
              tab.index,
              initialLocation: tab.index == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
