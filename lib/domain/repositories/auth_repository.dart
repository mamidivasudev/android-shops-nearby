import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> loginWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, String>> sendOtp(String mobile);

  Future<Either<Failure, UserEntity>> verifyOtp({
    required String mobile,
    required String otp,
    required String verificationId,
  });

  Future<Either<Failure, UserEntity>> loginWithGoogle();

  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required String role,
    String? shopName,
  });

  Future<Either<Failure, UserEntity>> getProfile();

  Future<Either<Failure, UserEntity>> updateProfile({
    String? name,
    String? avatarUrl,
    String? fcmToken,
  });

  Future<Either<Failure, bool>> logout();

  Future<Either<Failure, bool>> refreshToken();

  UserEntity? getCachedUser();
  String? getCachedToken();
}
