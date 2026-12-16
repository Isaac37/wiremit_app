import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/validators.dart';

void main() {
  group('Validate.document', () {
    const mb5 = 5 * 1024 * 1024;

    test('accepts JPG, PNG and PDF', () {
      expect(Validate.document('passport.jpg', 1000), isNull);
      expect(Validate.document('passport.jpeg', 1000), isNull);
      expect(Validate.document('id.png', 1000), isNull);
      expect(Validate.document('licence.pdf', 1000), isNull);
    });

    test('ignores the case of the extension', () {
      expect(Validate.document('ID.PDF', 1000), isNull);
    });

    test('rejects other types and names without an extension', () {
      expect(
        Validate.document('photo.gif', 1000),
        'Use a JPG, PNG or PDF file.',
      );
      expect(Validate.document('scan', 1000), 'Use a JPG, PNG or PDF file.');
    });

    test('rejects an empty file', () {
      expect(
        Validate.document('a.png', 0),
        'That file is empty. Try another one.',
      );
    });

    test('allows exactly 5 MB but not one byte more', () {
      expect(Validate.document('a.png', mb5), isNull);
      expect(
        Validate.document('a.png', mb5 + 1),
        'That file is over 5 MB. Try a smaller one.',
      );
    });
  });

  group('Validate.otp', () {
    test('accepts 6 digits, ignoring spaces around them', () {
      expect(Validate.otp('123456'), isNull);
      expect(Validate.otp(' 123456 '), isNull);
    });

    test('rejects too few digits or non-digits', () {
      expect(Validate.otp('12345'), 'Enter the 6-digit code.');
      expect(Validate.otp('12a456'), 'Enter the 6-digit code.');
    });

    test(
      '000000 is a valid format; the mock wallet rejects it, not the validator',
      () {
        expect(Validate.otp('000000'), isNull);
      },
    );
  });
}
