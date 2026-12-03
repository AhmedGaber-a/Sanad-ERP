import 'package:flutter_test/flutter_test.dart';
import 'package:sanad_erp/core/utils/validators.dart';

void main() {
  group('AppValidators', () {
    test('validates email format with Arabic errors', () {
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('invalid-email'), isNotNull);
      expect(AppValidators.validateEmail('staff@sanad.edu.eg'), isNull);
    });

    test('validates non-empty password', () {
      expect(AppValidators.validatePassword(''), isNotNull);
      expect(AppValidators.validatePassword('secret123'), isNull);
    });

    test('validates integer score between 0 and 100', () {
      expect(AppValidators.validateScore(''), isNotNull);
      expect(AppValidators.validateScore('-1'), isNotNull);
      expect(AppValidators.validateScore('101'), isNotNull);
      expect(AppValidators.validateScore('85.5'), isNotNull);
      expect(AppValidators.validateScore('0'), isNull);
      expect(AppValidators.validateScore('100'), isNull);
      expect(AppValidators.validateScore('88'), isNull);
    });
  });
}
