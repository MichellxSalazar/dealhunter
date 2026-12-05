import 'package:dealhunter/features/auth/domain/app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> restoreSession();
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> signUp(
    String email,
    String password,
    String username,
    String role,
  );
  Future<void> signOut();
}
