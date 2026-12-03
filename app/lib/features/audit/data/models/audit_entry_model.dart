import '../../domain/entities/audit_entry.dart';

class AuditEntryModel {
  const AuditEntryModel(this.entity);

  factory AuditEntryModel.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'] ?? json['time'];
    return AuditEntryModel(
      AuditEntry(
        id: (json['id'] as String? ?? '').trim(),
        actor: (json['actor'] as String? ?? '').trim(),
        action: (json['action'] as String? ?? '').trim(),
        target: (json['target'] as String?)?.trim(),
        createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
      ),
    );
  }

  final AuditEntry entity;
}
