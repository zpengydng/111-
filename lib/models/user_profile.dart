class UserSession {
  const UserSession({
    required this.accessToken,
    this.refreshToken,
    required this.userId,
    this.email,
    this.phone,
  });

  final String accessToken;
  final String? refreshToken;
  final String userId;
  final String? email;
  final String? phone;
}

class UserProfile {
  const UserProfile({
    required this.ownerId,
    required this.nickname,
    this.dept = '',
    this.contact = '',
    this.avatar,
    this.isAdmin = false,
    this.isDev = false,
    this.bindPhone,
    this.bindEmail,
  });

  final String ownerId;
  final String nickname;
  final String dept;
  final String contact;
  final String? avatar;
  final bool isAdmin;
  final bool isDev;
  final String? bindPhone;
  final String? bindEmail;

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    return UserProfile(
      ownerId: (j['owner_id'] ?? '').toString(),
      nickname: (j['nickname'] ?? '同学').toString(),
      dept: (j['dept'] ?? '').toString(),
      contact: (j['contact'] ?? '').toString(),
      avatar: j['avatar']?.toString(),
      isAdmin: j['is_admin'] == true,
      isDev: j['is_dev'] == true,
      bindPhone: j['bind_phone']?.toString(),
      bindEmail: j['bind_email']?.toString(),
    );
  }
}
