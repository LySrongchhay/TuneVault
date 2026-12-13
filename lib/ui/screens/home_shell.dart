import 'package:flutter/material.dart';
import 'package:tune_vault/ui/screens/discover.dart';
import 'package:tune_vault/ui/screens/library.dart';
import 'package:tune_vault/ui/screens/playlist.dart';
import 'package:tune_vault/ui/widget/bottom_navbar.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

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
      body: switch (currentTab) {
        NavTabs.library => Library(),
        NavTabs.playlist => Playlist(),
        NavTabs.discover => Discover(),
      },
      bottomNavigationBar: BottomNavbar(
        currentTab: currentTab,
        onTap: (t) => onScreenChange(t),
      ),
    );
  }
}
