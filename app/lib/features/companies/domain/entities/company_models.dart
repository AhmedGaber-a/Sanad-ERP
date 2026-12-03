class PartnerCompany {
  const PartnerCompany({
    required this.id,
    required this.name,
    required this.contactEmail,
    this.createdAt,
  });

  final String id;
  final String name;
  final String contactEmail;
  final DateTime? createdAt;
}

class CompanyCase {
  const CompanyCase({
    required this.id,
    required this.companyId,
    required this.title,
    required this.type,
    required this.state,
    this.companyName,
    this.createdAt,
  });

  static const List<String> workflowOrder = [
    'RECEIVED',
    'FILES_REVIEWED',
    'DEMO_CHECKED',
    'SENT_TO_COMPANY',
    'COMPANY_REVIEWED',
    'PUBLISHED',
  ];

  final String id;
  final String companyId;
  final String title;
  /// 'SOLO' or 'TEAM'
  final String type;
  final String state;
  final String? companyName;
  final DateTime? createdAt;

  String? get nextState {
    final index = workflowOrder.indexOf(state.toUpperCase());
    if (index < 0 || index >= workflowOrder.length - 1) {
      return null;
    }
    return workflowOrder[index + 1];
  }
}

class ProfessionalEvaluation {
  const ProfessionalEvaluation({
    required this.id,
    required this.caseId,
    required this.studentId,
    required this.scorePercent,
    required this.published,
    this.notes,
    this.createdAt,
  });

  final String id;
  final String caseId;
  final String studentId;
  final int scorePercent;
  final bool published;
  final String? notes;
  final DateTime? createdAt;
}
