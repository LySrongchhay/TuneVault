import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tune_vault/ui/theme/app_color.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';

class HomeShell extends StatelessWidget {
  HomeShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  // NavTabs currentTab = NavTabs.library;

  // void onScreenChange(NavTabs tab) {
  //   setState(() {
  //     currentTab = tab;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    //   return Scaffold(
    //     body: switch (currentTab) {
    //       NavTabs.library => Library(),
    //       NavTabs.playlist => Playlist(),
    //       NavTabs.discover => Discover(),
    //     },
    //     bottomNavigationBar: BottomNavbar(
    //       currentTab: currentTab,
    //       onTap: (t) => onScreenChange(t),
    //     ),
    //   );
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
      body: Column(children: [Expanded(child: navigationShell)]),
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
