import 'package:dealhunter/features/auth/domain/app_user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.id,
    required super.email,
    required super.username,
    required super.role,
  });

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    required String email,
  }) {
    return UserModel(
      id: json['id'] as String,
      email: email,
      username: json['username'] as String,
      role: json['role'] as String,
    );
  }
}
