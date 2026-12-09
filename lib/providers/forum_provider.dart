import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/workbuddy_client.dart';
import '../models/forum_post.dart';
import 'auth_provider.dart';

class ForumController extends AsyncNotifier<List<ForumPost>> {
  WorkBuddyClient get _client => ref.read(workBuddyClientProvider);

  @override
  Future<List<ForumPost>> build() async {
    return _fetchPosts();
  }

  Future<List<ForumPost>> _fetchPosts() async {
    final posts = await _client.listPosts();
    return Future.wait(
      posts.map((p) async {
        if (p.image != null && p.image!.isNotEmpty) {
          final url = await _client.createSignedImageUrl(p.image!);
          return p.copyWith(signedImageUrl: url);
        }
        return p;
      }),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchPosts);
  }

  Future<void> publish({required String body, String visibility = 'public'}) async {
    final auth = ref.read(authProvider);
    final created = await _client.createPost(
      body: body,
      ownerName: auth.displayName,
      visibility: visibility,
    );
    final current = state.valueOrNull ?? const <ForumPost>[];
    state = AsyncValue.data([created, ...current]);
  }

  Future<void> toggleLike(ForumPost post) async {
    final nextLiked = !post.likedByMe;
    final current = state.valueOrNull ?? const <ForumPost>[];
    state = AsyncValue.data([
      for (final p in current)
        if (p.id == post.id)
          p.copyWith(
            likedByMe: nextLiked,
            likeCount: (p.likeCount + (nextLiked ? 1 : -1)).clamp(0, 999999),
          )
        else
          p,
    ]);
    try {
      await _client.setPostLike(post.id, nextLiked);
    } catch (_) {
      state = AsyncValue.data(current);
      rethrow;
    }
  }
}

final forumProvider = AsyncNotifierProvider<ForumController, List<ForumPost>>(
  ForumController.new,
);
