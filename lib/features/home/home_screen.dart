import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class _HubTileData {
  const _HubTileData(this.idx, this.title, this.desc, this.icon, this.route);
  final String idx;
  final String title;
  final String desc;
  final IconData icon;
  final String route;
}

const _coreTiles = [
  _HubTileData('01', '论坛', '发帖、吐槽、找搭子，什么都能聊。', Icons.chat_bubble_outline_rounded, '/forum'),
  _HubTileData('02', '任务', '接活、帮忙、赚点奖励，或发任务找人。', Icons.assignment_outlined, '/soon/任务'),
  _HubTileData('03', '游戏厅', '小游戏和交互栏目，点开就能玩。', Icons.sports_esports_outlined, '/soon/游戏厅'),
  _HubTileData('04', 'AI 搭子', '带上自己的 API，和 AI 轻聊或深挖。', Icons.auto_awesome_outlined, '/soon/AI 搭子'),
  _HubTileData('05', '工具箱', '待办、抽签、骰子、倒计时。', Icons.handyman_outlined, '/soon/工具箱'),
  _HubTileData('06', '公告墙', '通知、活动、停水停电都在这里看。', Icons.campaign_outlined, '/soon/公告墙'),
];

const _moreTiles = [
  _HubTileData('07', '匿名树洞', '不敢说的话匿名倒出来。', Icons.sentiment_satisfied_outlined, '/soon/匿名树洞'),
  _HubTileData('08', '组队拼车', '找搭子、拼车、接龙报名。', Icons.group_outlined, '/soon/组队拼车'),
  _HubTileData('09', '共享资源', '课件、网盘、实用链接收藏。', Icons.folder_open_outlined, '/soon/共享资源'),
  _HubTileData('10', '投票', '发起投票做决定，实时看结果。', Icons.poll_outlined, '/soon/投票'),
  _HubTileData('11', '系统邮件', '开发者通知与赞我的提醒。', Icons.mail_outline_rounded, '/soon/系统邮件'),
  _HubTileData('12', '信息', '和同学一对一私信会话。', Icons.forum_outlined, '/soon/信息'),
  _HubTileData('13', '通知中心', '邮件、私信、公告一处看完。', Icons.notifications_none_rounded, '/soon/通知中心'),
];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('首页'),
        actions: [
          if (!auth.isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: OutlinedButton(
                onPressed: () => context.push('/login'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  minimumSize: const Size(0, 34),
                  shape: const StadiumBorder(),
                ),
                child: const Text('登录', style: TextStyle(fontSize: 13)),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                label: Text(auth.displayName, style: TextStyle(fontSize: 12.5, color: paper.ink)),
                backgroundColor: paper.cardElevated,
                side: BorderSide(color: paper.border),
                onPressed: () => context.go('/settings'),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(
            '课间 · 校园多功能小站',
            style: TextStyle(fontSize: 11.5, letterSpacing: 1.0, color: paper.inkMuted),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '十分钟，\n', style: AppTheme.displaySerif(context, size: 25)),
                TextSpan(
                  text: '装下整个校园。',
                  style: AppTheme.displaySerif(context, size: 25, color: paper.accentText)
                      .copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '发帖、接任务、玩两把、找搭子聊两句。想干什么，从下面挑一个。',
            style: TextStyle(fontSize: 13.5, height: 1.55, color: paper.inkSoft),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => context.go('/forum'),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                  label: const Text('去论坛逛逛'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/soon/任务'),
                  icon: const Icon(Icons.assignment_outlined, size: 17),
                  label: const Text('看看任务'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _TileGrid(tiles: _coreTiles),
          const SizedBox(height: 14),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                title: Text(
                  '更多校园功能（树洞 · 组队 · 资源 · 投票等）',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: paper.inkSoft),
                ),
                children: [_TileGrid(tiles: _moreTiles)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles});
  final List<_HubTileData> tiles;

  @override
  Widget build(BuildContext context) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.32,
      ),
      itemBuilder: (context, i) {
        final t = tiles[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (t.route == '/forum') {
                context.go('/forum');
              } else {
                context.push(t.route);
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: paper.iconTile,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: paper.border),
                        ),
                        child: Icon(t.icon, size: 17, color: paper.iconFg),
                      ),
                      Text(
                        t.idx,
                        style: AppTheme.tabularStyle.copyWith(fontSize: 11, color: paper.inkMuted),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    t.title,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: paper.ink),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    t.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, height: 1.4, color: paper.inkSoft),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
