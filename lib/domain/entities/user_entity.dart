import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final UserRole role;
  final String? avatarUrl;
  final String? fcmToken;
  final DateTime createdAt;
  final bool isActive;

  const UserEntity({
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

  @override
  List<Object?> get props =>
      [id, name, email, mobile, role, avatarUrl, isActive];
}
