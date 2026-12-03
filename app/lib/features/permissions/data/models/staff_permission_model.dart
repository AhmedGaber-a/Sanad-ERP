import '../../domain/entities/staff_permission.dart';

class StaffPermissionModel {
  const StaffPermissionModel(this.entity);

  factory StaffPermissionModel.fromJson(Map<String, dynamic> json) {
    final rawPerms = json['permissions'] as List<dynamic>? ?? const [];
    return StaffPermissionModel(
      StaffPermissionItem(
        staffEmail: (json['staffEmail'] as String? ??
                json['email'] as String? ??
                '')
            .trim(),
        role: (json['role'] as String? ?? '').trim(),
        permissions: rawPerms
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      ),
    );
  }

  final StaffPermissionItem entity;
}
