import 'package:flutter/material.dart';
import 'package:tune_vault/ui/theme/app_color.dart';

enum NavTabs {
  library(label: 'Library', icon: Icons.home_outlined),
  playlist(label: 'Playlist', icon: Icons.music_note_outlined),
  discover(label: 'Discover', icon: Icons.auto_awesome_outlined);

  const NavTabs({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({
    super.key,
    required this.onTap,
    required this.currentTab,
  });
  final NavTabs currentTab;
  final ValueChanged<NavTabs> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,

        children: [
          for(final navTab in NavTabs.values)
            BottomNavItem(
            icon: navTab.icon,
            onTap: () => onTap(navTab),
            isSelected: currentTab == navTab,
            label: navTab.label,
          ),
        ],
      ),
    );
  }
}

class BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const BottomNavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final itemColor = isSelected ? AppColors.accent : AppColors.muted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.rose.withValues(alpha: 0.6)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: itemColor),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: itemColor,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
