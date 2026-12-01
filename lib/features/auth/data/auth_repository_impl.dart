import 'package:dealhunter/features/auth/data/auth_remote_service.dart';
import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';

/// Todo(Madelyn): implementar usando mapError de core/error.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.service);

  final AuthRemoteService service;

  @override
  Future<AppUser?> restoreSession() => throw UnimplementedError();

  @override
  Future<AppUser> signIn(String email, String password) =>
      throw UnimplementedError();

  @override
  Future<AppUser> signUp(
    String email,
    String password,
    String username,
    String role,
  ) => throw UnimplementedError();

  @override
  Future<void> signOut() => throw UnimplementedError();
}
