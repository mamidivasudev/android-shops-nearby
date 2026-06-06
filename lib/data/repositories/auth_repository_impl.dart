import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/errors/failures.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../datasources/remote/auth_remote_datasource.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _remote;
  final SharedPreferences _prefs;
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthRepositoryImpl({
    required AuthRemoteDatasource remote,
    required SharedPreferences prefs,
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
  })  : _remote = remote,
        _prefs = prefs,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Future<void> _saveTokens(String access, String refresh) async {
    await _prefs.setString(AppConstants.tokenKey, access);
    await _prefs.setString(AppConstants.refreshTokenKey, refresh);
  }

  Future<void> _saveUser(UserModel user) async {
    await _prefs.setString(AppConstants.userKey, user.toJson().toString());
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _remote.loginWithEmail(email, password);
      await _saveTokens(result.accessToken, result.refreshToken);
      await _saveUser(result.user);
      return Right(result.user.toEntity());
    } on UnauthorizedException catch (e) {
      return Left(AuthFailure(e.message));
    } on AppException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> sendOtp(String mobile) async {
    try {
      final verificationId = await _remote.sendOtp(mobile);
      return Right(verificationId);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> verifyOtp({
    required String mobile,
    required String otp,
    required String verificationId,
  }) async {
    try {
      final result = await _remote.verifyOtp(mobile, otp, verificationId);
      await _saveTokens(result.accessToken, result.refreshToken);
      await _saveUser(result.user);
      return Right(result.user.toEntity());
    } on AppException catch (e) {
      return Left(AuthFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return const Left(AuthFailure('Google sign-in cancelled'));
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) return const Left(AuthFailure('Google token not found'));
      final result = await _remote.loginWithGoogle(idToken);
      await _saveTokens(result.accessToken, result.refreshToken);
      await _saveUser(result.user);
      return Right(result.user.toEntity());
    } on AppException catch (e) {
      return Left(AuthFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required String role,
    String? shopName,
  }) async {
    try {
      final result = await _remote.register({
        'name': name,
        'email': email,
        'mobile': mobile,
        'password': password,
        'role': role,
        if (shopName != null) 'shop_name': shopName,
      });
      await _saveTokens(result.accessToken, result.refreshToken);
      await _saveUser(result.user);
      return Right(result.user.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getProfile() async {
    try {
      final user = await _remote.getProfile();
      await _saveUser(user);
      return Right(user.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? avatarUrl,
    String? fcmToken,
  }) async {
    try {
      final user = await _remote.updateProfile({
        if (name != null) 'name': name,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        if (fcmToken != null) 'fcm_token': fcmToken,
      });
      return Right(user.toEntity());
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> logout() async {
    try {
      await _remote.logout();
      await _prefs.remove(AppConstants.tokenKey);
      await _prefs.remove(AppConstants.refreshTokenKey);
      await _prefs.remove(AppConstants.userKey);
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      return const Right(true);
    } on AppException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, bool>> refreshToken() async {
    try {
      final refresh = _prefs.getString(AppConstants.refreshTokenKey);
      if (refresh == null) return const Left(AuthFailure());
      final result = await _remote.refreshToken(refresh);
      await _saveTokens(result.accessToken, result.refreshToken);
      return const Right(true);
    } on AppException catch (e) {
      return Left(AuthFailure(e.message));
    }
  }

  @override
  UserEntity? getCachedUser() {
    // TODO: Deserialize from prefs properly with json_serializable
    return null;
  }

  @override
  String? getCachedToken() =>
      _prefs.getString(AppConstants.tokenKey);
}
