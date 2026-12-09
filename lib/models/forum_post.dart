class ForumPost {
  const ForumPost({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.body,
    this.image,
    this.signedImageUrl,
    this.video,
    this.pinned = false,
    this.visibility = 'public',
    required this.createdAt,
    this.likeCount = 0,
    this.likedByMe = false,
    this.replyCount = 0,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String body;
  final String? image;
  final String? signedImageUrl;
  final String? video;
  final bool pinned;
  final String visibility;
  final DateTime createdAt;
  final int likeCount;
  final bool likedByMe;
  final int replyCount;

  ForumPost copyWith({
    String? signedImageUrl,
    int? likeCount,
    bool? likedByMe,
    int? replyCount,
  }) {
    return ForumPost(
      id: id,
      ownerId: ownerId,
      ownerName: ownerName,
      body: body,
      image: image,
      signedImageUrl: signedImageUrl ?? this.signedImageUrl,
      video: video,
      pinned: pinned,
      visibility: visibility,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      likedByMe: likedByMe ?? this.likedByMe,
      replyCount: replyCount ?? this.replyCount,
    );
  }

  factory ForumPost.fromJson(Map<String, dynamic> j) {
    return ForumPost(
      id: (j['id'] ?? '').toString(),
      ownerId: (j['owner_id'] ?? '').toString(),
      ownerName: (j['owner_name'] ?? '匿名同学').toString(),
      body: (j['body'] ?? '').toString(),
      image: j['image']?.toString(),
      video: j['video']?.toString(),
      pinned: j['pinned'] == true,
      visibility: (j['visibility'] ?? 'public').toString(),
      createdAt: DateTime.tryParse((j['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class ForumReply {
  const ForumReply({
    required this.id,
    required this.postId,
    required this.ownerId,
    required this.ownerName,
    required this.body,
    this.pinned = false,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String ownerId;
  final String ownerName;
  final String body;
  final bool pinned;
  final DateTime createdAt;

  factory ForumReply.fromJson(Map<String, dynamic> j) {
    return ForumReply(
      id: (j['id'] ?? '').toString(),
      postId: (j['post_id'] ?? '').toString(),
      ownerId: (j['owner_id'] ?? '').toString(),
      ownerName: (j['owner_name'] ?? '同学').toString(),
      body: (j['body'] ?? '').toString(),
      pinned: j['pinned'] == true,
      createdAt: DateTime.tryParse((j['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
