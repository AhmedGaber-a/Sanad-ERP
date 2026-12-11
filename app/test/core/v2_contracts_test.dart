import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sanad_erp/core/network/dio_client.dart';
import 'package:sanad_erp/core/storage/secure_token_store.dart';
import 'package:sanad_erp/features/audit/data/models/audit_entry_model.dart';
import 'package:sanad_erp/features/permissions/data/models/staff_permission_model.dart';
import 'package:sanad_erp/features/security_review/data/models/security_review_model.dart';
import 'package:sanad_erp/features/tickets/data/models/ticket_model.dart';

class _MockStore extends Mock implements SecureTokenStore {}

void main() {
  test('DioClient.unwrapItem unwraps { item: {...} } and bare maps', () {
    final client = DioClient(
      tokenStore: _MockStore(),
      onUnauthorized: () {},
      baseUrl: 'https://example.test',
    );

    final wrapped = client.unwrapItem({
      'item': {'id': 'c1', 'name': 'Partner'},
      'event': {'id': 'e1'},
    });
    expect(wrapped['id'], 'c1');
    expect(wrapped['name'], 'Partner');

    final bare = client.unwrapItem({'id': 'p1', 'title': 'Proj'});
    expect(bare['id'], 'p1');
  });

  test('StaffPermissionModel parses single permission + grantedBy schema', () {
    final model = StaffPermissionModel.fromJson({
      'id': 'perm1',
      'staffEmail': 'staff@sanad.edu.eg',
      'permission': 'REVIEW_SUBMISSIONS',
      'grantedBy': 'admin@sanad.edu.eg',
      'createdAt': '2026-12-10T10:00:00.000Z',
    });

    expect(model.entity.staffEmail, 'staff@sanad.edu.eg');
    expect(model.entity.permissions, ['REVIEW_SUBMISSIONS']);
    expect(model.entity.grantedBy, 'admin@sanad.edu.eg');
  });

  test('AuditEntryModel combines targetType and targetId', () {
    final model = AuditEntryModel.fromJson({
      'id': 'a1',
      'actor': 'staff@sanad.edu.eg',
      'action': 'case.transition',
      'targetType': 'CompanyCase',
      'targetId': 'case_123',
      'createdAt': '2026-12-10T10:00:00.000Z',
    });

    expect(model.entity.target, 'CompanyCase: case_123');
  });

  test('SecurityReviewModel reads byStaff and TicketModel reads studentId', () {
    final review = SecurityReviewModel.fromJson({
      'id': 'sr1',
      'submissionId': 'sub_1',
      'result': 'PASSED',
      'byStaff': 'sec@sanad.edu.eg',
    });
    expect(review.entity.reviewedBy, 'sec@sanad.edu.eg');

    final ticket = TicketModel.fromJson({
      'id': 't1',
      'studentId': 'stu_9',
      'subject': 'مشكلة في التسليم',
      'status': 'OPEN',
    });
    expect(ticket.entity.studentId, 'stu_9');
  });
}
