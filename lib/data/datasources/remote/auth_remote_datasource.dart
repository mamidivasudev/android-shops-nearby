import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/user_model.dart';

abstract class AuthRemoteDatasource {
  Future<AuthResponseModel> loginWithEmail(String email, String password);
  Future<String> sendOtp(String mobile);
  Future<AuthResponseModel> verifyOtp(String mobile, String otp, String verificationId);
  Future<AuthResponseModel> loginWithGoogle(String googleToken);
  Future<AuthResponseModel> register(Map<String, dynamic> data);
  Future<UserModel> getProfile();
  Future<UserModel> updateProfile(Map<String, dynamic> data);
  Future<bool> logout();
  Future<AuthResponseModel> refreshToken(String token);
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final Dio _dio = DioClient.instance;

  @override
  Future<AuthResponseModel> loginWithEmail(String email, String password) async {
    try {
      final res = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return AuthResponseModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<String> sendOtp(String mobile) async {
    try {
      final res = await _dio.post('/auth/otp/send', data: {'mobile': mobile});
      return res.data['verification_id'] as String;
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> verifyOtp(
      String mobile, String otp, String verificationId) async {
    try {
      final res = await _dio.post('/auth/otp/verify', data: {
        'mobile': mobile,
        'otp': otp,
        'verification_id': verificationId,
      });
      return AuthResponseModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> loginWithGoogle(String googleToken) async {
    try {
      final res = await _dio.post('/auth/google', data: {'token': googleToken});
      return AuthResponseModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> register(Map<String, dynamic> data) async {
    try {
      final res = await _dio.post('/auth/register', data: data);
      return AuthResponseModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<UserModel> getProfile() async {
    try {
      final res = await _dio.get('/auth/profile');
      return UserModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final res = await _dio.put('/auth/profile', data: data);
      return UserModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<bool> logout() async {
    try {
      await _dio.post('/auth/logout');
      return true;
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }

  @override
  Future<AuthResponseModel> refreshToken(String token) async {
    try {
      final res = await _dio.post('/auth/refresh', data: {'refresh_token': token});
      return AuthResponseModel.fromJson(res.data);
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }
}
