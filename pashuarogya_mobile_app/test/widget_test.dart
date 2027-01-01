import 'package:flutter_test/flutter_test.dart';
import 'package:pashuarogya_mobile_app/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('accepts a valid email address', () {
      expect(Validators.email('farmer@example.com'), isNull);
    });

    test('rejects an invalid email address', () {
      expect(Validators.email('not-an-email'), isNotNull);
    });

    test('requires a password of at least eight characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('1234567'), isNotNull);
      expect(Validators.password('secure123'), isNull);
    });

    test('validates phone numbers with an optional country prefix', () {
      expect(Validators.phone('+919876543210'), isNull);
      expect(Validators.phone('9876543210'), isNull);
      expect(Validators.phone('123'), isNotNull);
    });
  });
}
