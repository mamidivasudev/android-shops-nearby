import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

// ---------------------------------------------------------------------------
// Infrastructure providers
// ---------------------------------------------------------------------------

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(); // Overridden in main.dart via override
});

final authRemoteDatasourceProvider = Provider<AuthRemoteDatasource>((ref) {
  return AuthRemoteDatasourceImpl();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remote: ref.read(authRemoteDatasourceProvider),
    prefs: ref.read(sharedPreferencesProvider),
  );
});

// ---------------------------------------------------------------------------
// Auth state
// ---------------------------------------------------------------------------

class AuthState {
  final UserEntity? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  bool get isAuthenticated => user != null;
  UserRole? get role => user?.role;

  AuthState copyWith({UserEntity? user, bool? isLoading, String? error}) =>
      AuthState(
        user: user ?? this.user,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  AuthState clearUser() => const AuthState();
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AuthState()) {
    _init();
  }

  void _init() {
    final token = _repo.getCachedToken();
    if (token != null) {
      _fetchProfile();
    }
  }

  Future<void> _fetchProfile() async {
    state = state.copyWith(isLoading: true);
    final result = await _repo.getProfile();
    result.fold(
      (f) => state = const AuthState(),
      (user) => state = AuthState(user: user),
    );
  }

  Future<String?> loginWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.loginWithEmail(email: email, password: password);
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return f.message;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  Future<String?> sendOtp(String mobile) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.sendOtp(mobile);
    state = state.copyWith(isLoading: false);
    return result.fold(
      (f) => f.message,
      (verificationId) => null, // success - verificationId stored by caller
    );
  }

  Future<String?> verifyOtp(String mobile, String otp, String verificationId) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.verifyOtp(
      mobile: mobile,
      otp: otp,
      verificationId: verificationId,
    );
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return f.message;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  Future<String?> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.loginWithGoogle();
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return f.message;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  Future<String?> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required String role,
    String? shopName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.register(
      name: name,
      email: email,
      mobile: mobile,
      password: password,
      role: role,
      shopName: shopName,
    );
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return f.message;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState();
  }

  Future<String?> updateProfile({String? name, String? avatarUrl, String? fcmToken}) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repo.updateProfile(name: name, avatarUrl: avatarUrl, fcmToken: fcmToken);
    return result.fold(
      (f) {
        state = state.copyWith(isLoading: false, error: f.message);
        return f.message;
      },
      (user) {
        state = AuthState(user: user);
        return null;
      },
    );
  }

  void clearError() => state = state.copyWith(error: null);
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});
