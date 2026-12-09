import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/forum_post.dart';
import '../../providers/auth_provider.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.post});
  final ForumPost post;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _replyCtrl = TextEditingController();
  List<ForumReply> _replies = const [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadReplies();
  }

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReplies() async {
    try {
      final list = await ref.read(workBuddyClientProvider).listReplies(widget.post.id);
      if (mounted) setState(() { _replies = list; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendReply() async {
    final text = _replyCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    final auth = ref.read(authProvider);
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先登录后再评论')));
      return;
    }
    setState(() => _sending = true);
    try {
      final r = await ref.read(workBuddyClientProvider).createReply(
        postId: widget.post.id,
        body: text,
        ownerName: auth.displayName,
      );
      _replyCtrl.clear();
      if (mounted) setState(() => _replies = [..._replies, r]);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('评论失败：$e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _openFullscreenImage(String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              maxScale: 4,
              child: CachedNetworkImage(imageUrl: url),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paper = Theme.of(context).extension<PaperColors>()!;
    final p = widget.post;

    return Scaffold(
      appBar: AppBar(title: const Text('帖子详情')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.ownerName, style: TextStyle(fontWeight: FontWeight.w600, color: paper.ink)),
                        const SizedBox(height: 10),
                        SelectableText(p.body, style: TextStyle(fontSize: 15, height: 1.65, color: paper.ink)),
                        if (p.signedImageUrl != null) ...[
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () => _openFullscreenImage(p.signedImageUrl!),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: p.signedImageUrl!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('评论（${_replies.length}）', style: TextStyle(fontSize: 13, color: paper.inkMuted)),
                const SizedBox(height: 8),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_replies.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('还没有评论，来抢沙发吧。', style: TextStyle(color: paper.inkMuted))),
                  )
                else
                  ..._replies.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.ownerName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: paper.ink)),
                              const SizedBox(height: 4),
                              Text(r.body, style: TextStyle(fontSize: 14, height: 1.5, color: paper.inkSoft)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: paper.card,
              border: Border(top: BorderSide(color: paper.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyCtrl,
                      decoration: const InputDecoration(
                        hintText: '写一条评论…',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _sending ? null : _sendReply,
                    child: const Text('发送'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
