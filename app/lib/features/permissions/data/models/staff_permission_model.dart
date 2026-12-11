import '../../domain/entities/staff_permission.dart';

class StaffPermissionModel {
  const StaffPermissionModel(this.entity);

  factory StaffPermissionModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] as List<dynamic>?;
    final singlePerm = (json['permission'] as String? ?? '').trim();
    final permissions = rawPerms != null
        ? rawPerms
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : (singlePerm.isNotEmpty ? <String>[singlePerm] : const <String>[]);
    final rawCreated = json['createdAt'];

    return StaffPermissionModel(
      StaffPermissionItem(
        staffEmail: (json['staffEmail'] as String? ??
                json['email'] as String? ??
                '')
            .trim(),
        role: (json['role'] as String? ?? '').trim(),
        permissions: permissions,
        grantedBy: (json['grantedBy'] as String?)?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final StaffPermissionItem entity;
}
