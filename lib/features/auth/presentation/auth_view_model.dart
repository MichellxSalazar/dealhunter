import 'package:flutter/foundation.dart';

import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Todo(Madelyn): implementar. Debe llamar notifyListeners() en cada cambio
/// (el router escucha este ViewModel).
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);

  final AuthRepository repository;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;
  bool isLoading = false;
  String? errorMessage;

  /// STUB: pasa a "sin sesion" para que la app muestre /sign-in.
  Future<void> restoreSession() async {
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    throw UnimplementedError();
  }

  Future<void> signUp(
    String email,
    String password,
    String username,
    String role,
  ) async {
    throw UnimplementedError();
  }

  Future<void> signOut() async {
    throw UnimplementedError();
  }
}
