import '../../domain/entities/staff_session.dart';

class SessionModel {
  const SessionModel({
    required this.token,
    required this.role,
    required this.email,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final token = (json['token'] as String? ?? '').trim();
    final role = (json['role'] as String? ?? '').trim();
    final email = (json['email'] as String? ?? '').trim();
    if (token.isEmpty) {
      throw const FormatException('Missing auth token in login response');
    }
    return SessionModel(
      token: token,
      role: role,
      email: email,
    );
  }

  final String token;
  final String role;
  final String email;

  StaffSession toEntity() => StaffSession(
        token: token,
        role: role,
        email: email,
      );
}
