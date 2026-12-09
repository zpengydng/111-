import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'config.dart';
import '../models/forum_post.dart';
import '../models/user_profile.dart';

class OtpChallenge {
  const OtpChallenge({
    required this.phone,
    required this.verificationId,
    required this.isExistingUser,
  });

  final String phone;
  final String verificationId;
  final bool isExistingUser;
}

/// 对照 workbuddy-cloud.js 实现的轻量 Dart REST 客户端
class WorkBuddyClient {
  WorkBuddyClient()
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              AppConfig.accessKeyHeader: AppConfig.publishableKey,
              'Content-Type': 'application/json',
            },
          ),
        ),
        _storage = const FlutterSecureStorage();

  final Dio _dio;
  final FlutterSecureStorage _storage;

  static const _kAccess = 'wb.access_token';
  static const _kRefresh = 'wb.refresh_token';
  static const _kUid = 'wb.user_id';

  String? _accessToken;
  String? _refreshToken;
  String? _userId;

  String? get userId => _userId;
  bool get isLoggedIn => (_accessToken ?? '').isNotEmpty && (_userId ?? '').isNotEmpty;

  Map<String, String> _authHeaders({bool preferReturn = false}) {
    final h = <String, String>{
      AppConfig.accessKeyHeader: AppConfig.publishableKey,
    };
    if ((_accessToken ?? '').isNotEmpty) {
      h['Authorization'] = 'Bearer $_accessToken';
    }
    if (preferReturn) {
      h['Prefer'] = 'return=representation';
    }
    return h;
  }

  Future<UserSession?> restoreSession() async {
    _accessToken = await _storage.read(key: _kAccess);
    _refreshToken = await _storage.read(key: _kRefresh);
    _userId = await _storage.read(key: _kUid);
    if (!isLoggedIn) return null;
    try {
      final res = await _dio.get(
        '${AppConfig.authBase}/v1/user/me',
        options: Options(headers: _authHeaders()),
      );
      final data = res.data is Map ? Map<String, dynamic>.from(res.data) : <String, dynamic>{};
      final id = (data['id'] ?? data['user']?['id'] ?? _userId ?? '').toString();
      _userId = id;
      return UserSession(
        accessToken: _accessToken!,
        refreshToken: _refreshToken,
        userId: id,
        email: data['email']?.toString(),
        phone: data['phone']?.toString(),
      );
    } catch (_) {
      return UserSession(
        accessToken: _accessToken!,
        refreshToken: _refreshToken,
        userId: _userId!,
      );
    }
  }

  Future<void> _saveSession(Map<String, dynamic> raw) async {
    final token = (raw['access_token'] ?? raw['accessToken'] ?? '').toString();
    final refresh = (raw['refresh_token'] ?? raw['refreshToken'] ?? '').toString();
    final user = raw['user'] is Map ? Map<String, dynamic>.from(raw['user']) : <String, dynamic>{};
    final uid = (user['id'] ?? raw['user_id'] ?? _extractSub(token) ?? '').toString();
    if (token.isEmpty) {
      throw Exception('登录返回缺少访问令牌');
    }
    _accessToken = token;
    _refreshToken = refresh.isEmpty ? null : refresh;
    _userId = uid;
    await _storage.write(key: _kAccess, value: token);
    if (refresh.isNotEmpty) await _storage.write(key: _kRefresh, value: refresh);
    if (uid.isNotEmpty) await _storage.write(key: _kUid, value: uid);
  }

  String? _extractSub(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length < 2) return null;
      final normalized = base64Url.normalize(parts[1]);
      final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (payload is Map && payload['sub'] != null) {
        return payload['sub'].toString();
      }
    } catch (_) {}
    return null;
  }

  Future<OtpChallenge> sendPhoneOtp(String phone) async {
    final res = await _dio.post(
      '${AppConfig.authBase}/v1/verification',
      data: {'phone': phone},
      options: Options(headers: _authHeaders()),
    );
    final m = Map<String, dynamic>.from(res.data as Map);
    return OtpChallenge(
      phone: phone,
      verificationId: (m['verificationId'] ?? m['verification_id'] ?? '').toString(),
      isExistingUser: m['isExistingUser'] == true || m['is_existing_user'] == true,
    );
  }

  Future<UserSession> verifyPhoneOtp(OtpChallenge challenge, String code) async {
    final res = await _dio.post(
      '${AppConfig.authBase}/v1/verification/verify',
      data: {
        'phone': challenge.phone,
        'verificationId': challenge.verificationId,
        'isExistingUser': challenge.isExistingUser,
        'token': code,
      },
      options: Options(headers: _authHeaders()),
    );
    final m = Map<String, dynamic>.from(res.data as Map);
    await _saveSession(m);
    return UserSession(
      accessToken: _accessToken!,
      refreshToken: _refreshToken,
      userId: _userId!,
      phone: challenge.phone,
    );
  }

  Future<UserSession> signInWithEmail(String email, String password) async {
    final res = await _dio.post(
      '${AppConfig.authBase}/v1/signin',
      data: {'email': email.trim().toLowerCase(), 'password': password},
      options: Options(headers: _authHeaders()),
    );
    final m = Map<String, dynamic>.from(res.data as Map);
    await _saveSession(m);
    return UserSession(
      accessToken: _accessToken!,
      refreshToken: _refreshToken,
      userId: _userId!,
      email: email.trim().toLowerCase(),
    );
  }

  Future<void> signOut() async {
    try {
      if ((_accessToken ?? '').isNotEmpty) {
        await _dio.post(
          '${AppConfig.authBase}/v1/user/signout',
          options: Options(headers: _authHeaders()),
        );
      }
    } catch (_) {}
    _accessToken = null;
    _refreshToken = null;
    _userId = null;
    await _storage.deleteAll();
  }

  Future<UserProfile?> getMyProfile() async {
    if (!isLoggedIn) return null;
    final res = await _dio.get(
      '${AppConfig.dbBase}/profiles',
      queryParameters: {
        'select': 'owner_id,nickname,dept,contact,avatar,is_admin,is_dev,bind_phone,bind_email',
        'owner_id': 'eq.$_userId',
        'limit': 1,
      },
      options: Options(headers: _authHeaders()),
    );
    final list = res.data is List ? res.data as List : const [];
    if (list.isEmpty) return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(list.first as Map));
  }

  /// 拉取论坛帖子（含点赞统计与签名图 URL 解析）
  Future<List<ForumPost>> listPosts({int limit = 50}) async {
    final res = await _dio.get(
      '${AppConfig.dbBase}/posts',
      queryParameters: {
        'select': 'id,owner_id,owner_name,body,image,video,pinned,visibility,created_at',
        'hidden': 'eq.false',
        'order': 'pinned.desc,created_at.desc',
        'limit': limit,
      },
      options: Options(headers: _authHeaders()),
    );
    final rows = (res.data as List? ?? const [])
        .map((e) => ForumPost.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    // 批量拉取点赞数
    final likeMap = <String, int>{};
    final likedByMe = <String>{};
    try {
      final lkRes = await _dio.get(
        '${AppConfig.dbBase}/post_likes',
        queryParameters: {'select': 'post_id,owner_id', 'limit': 1000},
        options: Options(headers: _authHeaders()),
      );
      for (final item in (lkRes.data as List? ?? const [])) {
        final m = item as Map;
        final pid = (m['post_id'] ?? '').toString();
        likeMap[pid] = (likeMap[pid] ?? 0) + 1;
        if (_userId != null && (m['owner_id'] ?? '').toString() == _userId) {
          likedByMe.add(pid);
        }
      }
    } catch (_) {}

    return rows.map((p) {
      return p.copyWith(
        likeCount: likeMap[p.id] ?? 0,
        likedByMe: likedByMe.contains(p.id),
      );
    }).toList();
  }

  Future<ForumPost> createPost({
    required String body,
    required String ownerName,
    String visibility = 'public',
  }) async {
    final res = await _dio.post(
      '${AppConfig.dbBase}/posts',
      data: {
        'body': body.trim(),
        'owner_name': ownerName,
        'visibility': visibility,
      },
      options: Options(headers: _authHeaders(preferReturn: true)),
    );
    final list = res.data is List ? res.data as List : [res.data];
    return ForumPost.fromJson(Map<String, dynamic>.from(list.first as Map));
  }

  Future<void> setPostLike(String postId, bool like) async {
    if (!isLoggedIn) throw Exception('请先登录');
    if (like) {
      await _dio.post(
        '${AppConfig.dbBase}/post_likes',
        data: {'post_id': postId, 'owner_id': _userId},
        options: Options(headers: _authHeaders()),
      );
    } else {
      await _dio.delete(
        '${AppConfig.dbBase}/post_likes',
        queryParameters: {'post_id': 'eq.$postId', 'owner_id': 'eq.$_userId'},
        options: Options(headers: _authHeaders()),
      );
    }
  }

  Future<List<ForumReply>> listReplies(String postId) async {
    final res = await _dio.get(
      '${AppConfig.dbBase}/replies',
      queryParameters: {
        'select': 'id,post_id,owner_id,owner_name,body,pinned,created_at',
        'post_id': 'eq.$postId',
        'order': 'pinned.desc,created_at.asc',
        'limit': 200,
      },
      options: Options(headers: _authHeaders()),
    );
    return (res.data as List? ?? const [])
        .map((e) => ForumReply.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<ForumReply> createReply({
    required String postId,
    required String body,
    required String ownerName,
  }) async {
    final res = await _dio.post(
      '${AppConfig.dbBase}/replies',
      data: {
        'post_id': postId,
        'body': body.trim(),
        'owner_name': ownerName,
      },
      options: Options(headers: _authHeaders(preferReturn: true)),
    );
    final list = res.data is List ? res.data as List : [res.data];
    return ForumReply.fromJson(Map<String, dynamic>.from(list.first as Map));
  }

  Future<String?> createSignedImageUrl(String path, {int expiresIn = 3600}) async {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    try {
      final res = await _dio.post(
        '${AppConfig.storageBase}/object/sign/$path',
        data: {'expiresIn': expiresIn},
        options: Options(headers: _authHeaders()),
      );
      final m = res.data as Map?;
      final signed = m?['signedURL'] ?? m?['signedUrl'];
      if (signed is String && signed.isNotEmpty) {
        return signed.startsWith('http') ? signed : '${AppConfig.storageBase}$signed';
      }
    } catch (_) {}
    return null;
  }
}
