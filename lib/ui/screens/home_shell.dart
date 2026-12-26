import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/service/playback_controller.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';
import 'package:tune_vault/ui/widget/mini_player.dart';

class HomeShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final PlaybackController playbackController;
  final bool showAppBar;

  const HomeShell({
    super.key,
    required this.navigationShell,
    required this.playbackController,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final currentTab = NavTabs.values[navigationShell.currentIndex];
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: showAppBar
          ? AppBar(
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
            )
          : null,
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
