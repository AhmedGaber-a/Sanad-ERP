/// Represents an authenticated ERP staff session kept in memory.
/// Only [token] is ever persisted to secure storage.
class StaffSession {
  const StaffSession({
    required this.token,
    required this.role,
    required this.email,
  });

  final String token;
  final String role;
  final String email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StaffSession &&
          runtimeType == other.runtimeType &&
          token == other.token &&
          role == other.role &&
          email == other.email;

  @override
  int get hashCode => Object.hash(token, role, email);
}
