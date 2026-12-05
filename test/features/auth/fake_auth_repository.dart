import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  AppUser? currentUser;
  Object? errorToThrow;
  bool signOutCalled = false;

  @override
  Future<AppUser?> restoreSession() async {
    if (errorToThrow != null) throw errorToThrow!;
    return currentUser;
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    if (errorToThrow != null) throw errorToThrow!;
    final user = AppUser(
      id: 'user-1',
      email: email,
      username: 'madelyn_test',
      role: 'consumidor',
    );
    currentUser = user;
    return user;
  }

  @override
  Future<AppUser> signUp(
    String email,
    String password,
    String username,
    String role,
  ) async {
    if (errorToThrow != null) throw errorToThrow!;
    final user = AppUser(
      id: 'user-2',
      email: email,
      username: username,
      role: role,
    );
    currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    if (errorToThrow != null) throw errorToThrow!;
    signOutCalled = true;
    currentUser = null;
  }
}
