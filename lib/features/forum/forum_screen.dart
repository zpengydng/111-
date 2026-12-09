import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/forum_post.dart';
import '../../providers/auth_provider.dart';
import '../../providers/forum_provider.dart';
import 'post_composer_sheet.dart';
import 'post_detail_screen.dart';

class ForumScreen extends ConsumerWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final auth = ref.watch(authProvider);
    final postsAsync = ref.watch(forumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('论坛'),
        actions: [
          if (auth.isLoggedIn)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () {
                  showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: paper.card,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => const PostComposerSheet(),
                  );
                },
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('发帖', style: TextStyle(fontSize: 13)),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 34),
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(forumProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          children: [
            if (!auth.isLoggedIn) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('登录后即可发帖、传图与评论', style: TextStyle(fontWeight: FontWeight.w600, color: paper.ink)),
                            const SizedBox(height: 3),
                            Text('未登录也可先逛逛大家的动态。', style: TextStyle(fontSize: 12.5, color: paper.inkMuted)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: () => context.push('/login'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          minimumSize: const Size(0, 36),
                        ),
                        child: const Text('登录发帖', style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            postsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('帖子加载失败', style: TextStyle(fontWeight: FontWeight.w600, color: paper.ink)),
                      const SizedBox(height: 6),
                      Text('$err', style: TextStyle(fontSize: 12.5, color: paper.inkMuted)),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => ref.read(forumProvider.notifier).refresh(),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (posts) {
                if (posts.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text('还没有帖子，来做第一个发声的人吧。', style: TextStyle(color: paper.inkMuted))),
                  );
                }
                return Column(
                  children: [
                    for (final p in posts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PostCard(post: p),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerStatefulWidget {
  const _PostCard({required this.post});
  final ForumPost post;

  @override
  ConsumerState<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends ConsumerState<_PostCard> {
  bool _expanded = false;

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inHours < 1) return '${diff.inMinutes} 分钟前';
    if (diff.inDays < 1) return '${diff.inHours} 小时前';
    return '${diff.inDays} 天前';
  }

  @override
  Widget build(BuildContext context) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final accent = Theme.of(context).colorScheme.primary;
    final p = widget.post;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => PostDetailScreen(post: p)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: paper.iconTile,
                    child: Text(
                      p.ownerName.isNotEmpty ? p.ownerName.substring(0, 1) : '同',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: paper.iconFg),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(p.ownerName, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: paper.ink)),
                            if (p.pinned) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('置顶', style: TextStyle(fontSize: 10.5, color: paper.accentText)),
                              ),
                            ],
                          ],
                        ),
                        Text(_timeAgo(p.createdAt), style: TextStyle(fontSize: 11.5, color: paper.inkMuted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => setState(() => _expanded = !_expanded),
                child: Text(
                  p.body,
                  maxLines: _expanded ? null : 3,
                  overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, height: 1.6, color: paper.ink),
                ),
              ),
              if (p.signedImageUrl != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: CachedNetworkImage(
                      imageUrl: p.signedImageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: paper.cardElevated),
                      errorWidget: (_, __, ___) => Container(
                        color: paper.cardElevated,
                        alignment: Alignment.center,
                        child: Icon(Icons.broken_image_outlined, color: paper.inkMuted),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      try {
                        await ref.read(forumProvider.notifier).toggleLike(p);
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                        }
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            p.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: p.likedByMe ? accent : paper.inkMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${p.likeCount}',
                            style: AppTheme.tabularStyle.copyWith(fontSize: 12, color: paper.inkSoft),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Icon(Icons.mode_comment_outlined, size: 15, color: paper.inkMuted),
                  const SizedBox(width: 4),
                  Text('评论', style: TextStyle(fontSize: 12, color: paper.inkSoft)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
