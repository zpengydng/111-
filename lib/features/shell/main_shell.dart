import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final accent = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: paper.card,
          border: Border(top: BorderSide(color: paper.border)),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          indicatorColor: accent.withValues(alpha: 0.14),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (idx) {
            navigationShell.goBranch(
              idx,
              initialLocation: idx == navigationShell.currentIndex,
            );
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: paper.inkMuted),
              selectedIcon: Icon(Icons.home_rounded, color: accent),
              label: '首页',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded, color: paper.inkMuted),
              selectedIcon: Icon(Icons.chat_bubble_rounded, color: accent),
              label: '论坛',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: paper.inkMuted),
              selectedIcon: Icon(Icons.settings_rounded, color: accent),
              label: '设置',
            ),
          ],
        ),
      ),
    );
  }
}
