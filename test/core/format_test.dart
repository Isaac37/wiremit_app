import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/format.dart';
import 'package:wiremit_app/domain/models.dart';

void main() {
  group('money', () {
    test('formats cents with thousands separators', () {
      expect(Format.money(const Money(124050, 'USD')), 'USD 1,240.50');
      expect(Format.money(const Money(5, 'USD')), 'USD 0.05');
    });

    test('signs incoming and outgoing amounts', () {
      expect(
        Format.money(const Money(10000, 'USD'), signed: true),
        '+USD 100.00',
      );
      // A real minus sign (U+2212), not a hyphen.
      expect(
        Format.money(const Money(-10000, 'USD'), signed: true),
        '−USD 100.00',
      );
    });

    test('spoken form for screen readers', () {
      expect(
        Format.moneySpoken(const Money(124050, 'USD')),
        '1,240 US dollars and 50 cents',
      );
      expect(Format.moneySpoken(const Money(100, 'USD')), '1 US dollar');
    });
  });

  test('thousands', () {
    expect(Format.thousands(1234567), '1,234,567');
    expect(Format.thousands(999), '999');
  });

  group('card', () {
    test('masks and groups the number', () {
      expect(Format.maskedPan('4417'), '•••• •••• •••• 4417');
      expect(Format.pan('4000000000004417'), '4000 0000 0000 4417');
    });

    test('expiry is MM/YY', () {
      expect(Format.expiry(8, 2029), '08/29');
    });
  });

  group('activityTime', () {
    final now = DateTime(2026, 12, 15, 20, 0);

    test('today and yesterday', () {
      expect(
        Format.activityTime(DateTime(2026, 12, 15, 8, 12), now),
        'Today, 08:12',
      );
      expect(
        Format.activityTime(DateTime(2026, 12, 14, 21, 5), now),
        'Yesterday, 21:05',
      );
    });

    test('earlier this year shows day and month', () {
      expect(
        Format.activityTime(DateTime(2026, 3, 2, 9, 0), now),
        '2 Mar, 09:00',
      );
    });

    test('previous years show the year instead of the time', () {
      expect(
        Format.activityTime(DateTime(2025, 12, 30, 10, 0), now),
        '30 Dec 2025',
      );
    });
  });

  test('greeting changes at 12:00 and 17:00', () {
    expect(Format.greeting(DateTime(2026, 1, 1, 9)), 'Good morning');
    expect(Format.greeting(DateTime(2026, 1, 1, 12)), 'Good afternoon');
    expect(Format.greeting(DateTime(2026, 1, 1, 17)), 'Good evening');
  });

  test('initials', () {
    expect(Format.initials('Rudo Moyo'), 'RM');
    expect(Format.initials('Tariro M.'), 'TM');
    expect(Format.initials('  '), '');
  });

  test('countdown never goes negative', () {
    expect(Format.countdown(const Duration(seconds: 42)), '0:42');
    expect(Format.countdown(const Duration(seconds: -3)), '0:00');
  });

  test('fileSize', () {
    expect(Format.fileSize(5 * 1024 * 1024), '5.0 MB');
    expect(Format.fileSize(2048), '2 KB');
  });
}
