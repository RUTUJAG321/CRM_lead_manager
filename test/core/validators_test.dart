import 'package:crm_lead_manager/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('returns error when null or empty', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
    });

    test('returns error for invalid email formats', () {
      expect(Validators.email('admin'), 'Enter a valid email address');
      expect(Validators.email('admin@crm'), 'Enter a valid email address');
      expect(Validators.email('admin@.com'), 'Enter a valid email address');
    });

    test('returns null for valid email', () {
      expect(Validators.email('admin@crm.com'), isNull);
      expect(Validators.email('  user.name+1@company.co.in '), isNull);
    });
  });

  group('Validators.password', () {
    test('returns error when empty or shorter than 6 characters', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('12345'),
          'Password must be at least 6 characters');
    });

    test('returns null for valid password', () {
      expect(Validators.password('Admin@123'), isNull);
    });
  });

  group('Validators.required', () {
    test('returns field-specific error when empty', () {
      expect(Validators.required(null, 'Company'), 'Company is required');
      expect(Validators.required('  ', 'Name'), 'Name is required');
    });

    test('returns null for non-empty string', () {
      expect(Validators.required('NovaTech', 'Company'), isNull);
    });
  });

  group('Validators.phone', () {
    test('returns error when empty or invalid phone', () {
      expect(Validators.phone(null), 'Mobile number is required');
      expect(Validators.phone('12345'), 'Enter a valid mobile number');
      expect(Validators.phone('abc1234567'), 'Enter a valid mobile number');
    });

    test('returns null for valid 10 to 13 digit numbers', () {
      expect(Validators.phone('9876543210'), isNull);
      expect(Validators.phone('+919876543210'), isNull);
    });
  });
}
