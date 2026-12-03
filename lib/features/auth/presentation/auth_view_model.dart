import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/auth/domain/app_user.dart';
import 'package:dealhunter/features/auth/domain/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.repository);

  final AuthRepository repository;

  AuthStatus status = AuthStatus.unknown;
  AppUser? user;
  bool isLoading = false;
  String? errorMessage;

  Future<void> restoreSession() async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final restoredUser = await repository.restoreSession();
      user = restoredUser;
      status = restoredUser != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    } on AppFailure catch (failure) {
      user = null;
      status = AuthStatus.unauthenticated;
      errorMessage = failure.message;
    } catch (e) {
      user = null;
      status = AuthStatus.unauthenticated;
      errorMessage = mapError(e).message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final loggedUser = await repository.signIn(email.trim(), password);
      user = loggedUser;
      status = AuthStatus.authenticated;
    } on AppFailure catch (failure) {
      errorMessage = failure.message;
    } catch (e) {
      errorMessage = mapError(e).message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(
    String email,
    String password,
    String username,
    String role,
  ) async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final createdUser = await repository.signUp(
        email.trim(),
        password,
        username.trim(),
        role,
      );
      user = createdUser;
      status = AuthStatus.authenticated;
    } on AppFailure catch (failure) {
      errorMessage = failure.message;
    } catch (e) {
      errorMessage = mapError(e).message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await repository.signOut();
      user = null;
      status = AuthStatus.unauthenticated;
    } on AppFailure catch (failure) {
      errorMessage = failure.message;
    } catch (e) {
      errorMessage = mapError(e).message;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
