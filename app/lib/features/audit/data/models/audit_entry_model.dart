import '../../domain/entities/audit_entry.dart';

class AuditEntryModel {
  const AuditEntryModel(this.entity);

  factory AuditEntryModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'] ?? json['time'];
    final targetType = (json['targetType'] as String? ?? '').trim();
    final targetId = (json['targetId'] as String? ?? '').trim();
    final rawTarget = (json['target'] as String? ?? '').trim();
    final formattedTarget = rawTarget.isNotEmpty
        ? rawTarget
        : [
            if (targetType.isNotEmpty) targetType,
            if (targetId.isNotEmpty) targetId,
          ].join(': ');

    return AuditEntryModel(
      AuditEntry(
        id: (json['id'] as String? ?? '').trim(),
        actor: (json['actor'] as String? ?? '').trim(),
        action: (json['action'] as String? ?? '').trim(),
        target: formattedTarget.isEmpty ? null : formattedTarget,
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final AuditEntry entity;
}
