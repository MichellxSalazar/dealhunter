class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.role,
  });

  final String id;
  final String email;
  final String username;

  /// 'consumidor' o 'cazador'
  final String role;
}
