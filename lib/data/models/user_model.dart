import '../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String role;
  final String? avatarUrl;
  final String? fcmToken;
  final String createdAt;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.role,
    this.avatarUrl,
    this.fcmToken,
    required this.createdAt,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        role: json['role'] as String? ?? '',
        avatarUrl: json['avatar_url'] as String?,
        fcmToken: json['fcm_token'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'mobile': mobile,
        'role': role,
        'avatar_url': avatarUrl,
        'fcm_token': fcmToken,
        'created_at': createdAt,
        'is_active': isActive,
      };

  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email,
        mobile: mobile,
        role: UserRoleExtension.fromString(role),
        avatarUrl: avatarUrl,
        fcmToken: fcmToken,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        isActive: isActive,
      );
}

class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final UserModel user;

  const AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) => AuthResponseModel(
        accessToken: json['access_token'] as String? ?? '',
        refreshToken: json['refresh_token'] as String? ?? '',
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'user': user.toJson(),
      };
}
