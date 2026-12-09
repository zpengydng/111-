import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/workbuddy_client.dart';
import '../models/user_profile.dart';

final workBuddyClientProvider = Provider<WorkBuddyClient>((ref) {
  return WorkBuddyClient();
});

class AuthState {
  const AuthState({
    this.loading = true,
    this.session,
    this.profile,
    this.error,
  });

  final bool loading;
  final UserSession? session;
  final UserProfile? profile;
  final String? error;

  bool get isLoggedIn => session != null;
  String get displayName => profile?.nickname ?? session?.phone ?? session?.email ?? '还没登录';

  AuthState copyWith({
    bool? loading,
    UserSession? session,
    UserProfile? profile,
    String? error,
    bool clearSession = false,
  }) {
    return AuthState(
      loading: loading ?? this.loading,
      session: clearSession ? null : (session ?? this.session),
      profile: clearSession ? null : (profile ?? this.profile),
      error: error,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._client) : super(const AuthState()) {
    init();
  }

  final WorkBuddyClient _client;

  Future<void> init() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final session = await _client.restoreSession();
      final profile = session != null ? await _client.getMyProfile() : null;
      state = AuthState(loading: false, session: session, profile: profile);
    } catch (e) {
      state = AuthState(loading: false, error: e.toString());
    }
  }

  Future<OtpChallenge> sendPhoneCode(String phone) => _client.sendPhoneOtp(phone);

  Future<void> verifyPhoneCode(OtpChallenge challenge, String code) async {
    state = state.copyWith(loading: true, error: null);
    final session = await _client.verifyPhoneOtp(challenge, code);
    final profile = await _client.getMyProfile();
    state = AuthState(loading: false, session: session, profile: profile);
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    final session = await _client.signInWithEmail(email, password);
    final profile = await _client.getMyProfile();
    state = AuthState(loading: false, session: session, profile: profile);
  }

  Future<void> signOut() async {
    await _client.signOut();
    state = const AuthState(loading: false);
  }
}

final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.read(workBuddyClientProvider));
});
