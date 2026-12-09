import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/login_screen.dart';
import '../features/changelog/changelog_screen.dart';
import '../features/forum/forum_screen.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/forum', builder: (_, __) => const ForumScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
          ],
        ),
      ],
    ),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/changelog', builder: (_, __) => const ChangelogScreen()),
    GoRoute(
      path: '/soon/:title',
      builder: (context, state) {
        final title = state.pathParameters['title'] ?? '功能模块';
        final paper = Theme.of(context).extension<PaperColors>()!;
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                '「$title」已规划在 Phase 2 接入，数据表与云端接口已在 WorkBuddyClient 就绪。',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.6, color: paper.inkSoft),
              ),
            ),
          ),
        );
      },
    ),
  ],
);
