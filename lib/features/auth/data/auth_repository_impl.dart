import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/auth/data/auth_remote_service.dart';
import 'package:dealhunter/features/auth/data/user_model.dart';
import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.service);

  final AuthRemoteService service;

  @override
  Future<AppUser?> restoreSession() async {
    try {
      final currentUser = service.currentUser;
      if (currentUser == null) return null;

      final profile = await service.getProfile(currentUser.id);
      return UserModel.fromJson(profile, email: currentUser.email ?? '');
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    try {
      final response = await service.signIn(email: email, password: password);
      final user = response.user;
      if (user == null) {
        throw const AppFailure('No se pudo iniciar sesión.');
      }

      final profile = await service.getProfile(user.id);
      return UserModel.fromJson(profile, email: user.email ?? email);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<AppUser> signUp(
    String email,
    String password,
    String username,
    String role,
  ) async {
    try {
      final response = await service.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AppFailure(
          'No se pudo iniciar sesión automática. Verifica si la confirmación de correo está desactivada en Supabase.',
        );
      }

      final profile = await service.getProfile(user.id);
      return UserModel.fromJson(profile, email: user.email ?? email);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await service.signOut();
    } catch (e) {
      throw mapError(e);
    }
  }
}
