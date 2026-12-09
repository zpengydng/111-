import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final theme = ref.watch(themeProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: paper.iconTile,
                child: Text(
                  auth.displayName.isNotEmpty ? auth.displayName.substring(0, 1) : '同',
                  style: TextStyle(color: paper.iconFg, fontWeight: FontWeight.w600),
                ),
              ),
              title: Text(auth.displayName, style: TextStyle(fontWeight: FontWeight.w600, color: paper.ink)),
              subtitle: Text(
                auth.isLoggedIn ? (auth.profile?.dept.isNotEmpty == true ? auth.profile!.dept : '已登录 · 与网页端互通') : '登录后可发帖、评论与点赞',
                style: TextStyle(fontSize: 12.5, color: paper.inkMuted),
              ),
              trailing: auth.isLoggedIn
                  ? TextButton(
                      onPressed: () => ref.read(authProvider.notifier).signOut(),
                      child: const Text('退出'),
                    )
                  : FilledButton(
                      onPressed: () => context.push('/login'),
                      child: const Text('登录'),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('外观与主题', style: TextStyle(fontSize: 12.5, color: paper.inkMuted)),
          ),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('深浅模式', style: TextStyle(fontSize: 14, color: paper.ink)),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('自动')),
                          ButtonSegment(value: ThemeMode.light, label: Text('浅色')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('深色')),
                        ],
                        selected: {theme.mode},
                        onSelectionChanged: (s) => ref.read(themeProvider.notifier).setMode(s.first),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('强调色', style: TextStyle(fontSize: 14, color: paper.ink)),
                      Row(
                        children: [
                          for (final a in AppAccent.values)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: GestureDetector(
                                onTap: () => ref.read(themeProvider.notifier).setAccent(a),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: a.primary,
                                    shape: BoxShape.circle,
                                    border: theme.accent == a
                                        ? Border.all(color: paper.ink, width: 2.2)
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text('关于', style: TextStyle(fontSize: 12.5, color: paper.inkMuted)),
          ),
          Card(
            child: ListTile(
              title: Text('更新日志', style: TextStyle(color: paper.ink)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppConfig.appVersionLabel, style: AppTheme.tabularStyle.copyWith(color: paper.inkMuted)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, color: paper.inkMuted),
                ],
              ),
              onTap: () => context.push('/changelog'),
            ),
          ),
        ],
      ),
    );
  }
}
