import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/changelog_entry.dart';

class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final accent = Theme.of(context).colorScheme.primary;

    // 按日期分组
    final grouped = <String, List<ChangelogEntry>>{};
    for (final e in kChangelogEntries) {
      grouped.putIfAbsent(e.date, () => []).add(e);
    }
    final dates = grouped.keys.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('更新日志')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: dates.length,
        itemBuilder: (context, idx) {
          final date = dates[idx];
          final entries = grouped[date]!;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  initiallyExpanded: idx < 2,
                  title: Text(
                    idx == 0 ? '$date · 最近' : date,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: paper.ink),
                  ),
                  trailing: Text(
                    '${entries.length} 条',
                    style: AppTheme.tabularStyle.copyWith(fontSize: 12, color: paper.inkMuted),
                  ),
                  children: [
                    for (final e in entries)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'v${e.version}',
                                    style: AppTheme.tabularStyle.copyWith(fontSize: 11.5, color: paper.accentText),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    e.title,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: paper.ink),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final item in e.items)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text('• $item', style: TextStyle(fontSize: 13, height: 1.5, color: paper.inkSoft)),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
