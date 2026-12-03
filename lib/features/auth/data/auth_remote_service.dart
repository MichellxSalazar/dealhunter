import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRemoteService {
  const AuthRemoteService(this.client);

  final SupabaseClient client;

  User? get currentUser => client.auth.currentUser;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) {
    return client.auth.signUp(
      email: email,
      password: password,
      data: <String, dynamic>{'username': username, 'role': role},
    );
  }

  Future<void> signOut() {
    return client.auth.signOut();
  }

  Future<Map<String, dynamic>> getProfile(String userId) {
    return client.from('profiles').select().eq('id', userId).single();
  }
}
