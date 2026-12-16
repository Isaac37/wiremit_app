import '../domain/models.dart';

/// All display formatting in one place, so screens never build strings
/// from raw numbers or dates.
abstract final class Format {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// `USD 1,240.50`; with [signed], `+USD 100.00` / `−USD 100.00`.
  static String money(Money m, {bool signed = false}) {
    final abs = m.cents.abs();
    final sign = m.cents < 0 ? '−' : (signed ? '+' : '');
    return '$sign${m.currency} ${thousands(abs ~/ 100)}.${(abs % 100).toString().padLeft(2, '0')}';
  }

  /// `1,240 US dollars and 50 cents`, for screen readers.
  static String moneySpoken(Money m) {
    final abs = m.cents.abs(), whole = abs ~/ 100, cents = abs % 100;
    final unit = m.currency == 'USD'
        ? (whole == 1 ? 'US dollar' : 'US dollars')
        : m.currency;
    return cents == 0
        ? '${thousands(whole)} $unit'
        : '${thousands(whole)} $unit and $cents cents';
  }

  static String thousands(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  static String maskedPan(String last4) => '•••• •••• •••• $last4';
  static String shortPan(String last4) => '•••• $last4';

  /// `4000 0000 0000 4417`.
  static String pan(String digits) =>
      digits.replaceAllMapped(RegExp(r'.{4}(?!$)'), (m) => '${m[0]} ');

  static String expiry(int month, int year) =>
      '${month.toString().padLeft(2, '0')}/${(year % 100).toString().padLeft(2, '0')}';

  /// `Today, 08:12`, `Yesterday, 21:05`, `2 Mar, 09:00`, `30 Dec 2025`.
  static String activityTime(DateTime when, DateTime now) {
    final t = when.toLocal();
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(t.year, t.month, t.day)).inDays;
    final hm = '${_two(t.hour)}:${_two(t.minute)}';
    if (days == 0) return 'Today, $hm';
    if (days == 1) return 'Yesterday, $hm';
    if (t.year == now.year) return '${t.day} ${_months[t.month - 1]}, $hm';
    return '${t.day} ${_months[t.month - 1]} ${t.year}';
  }

  static String updatedAgo(DateTime updated, DateTime now) {
    final d = now.difference(updated);
    if (d.inMinutes < 1) return 'Updated just now';
    if (d.inHours < 1) return 'Updated ${d.inMinutes} min ago';
    return 'Updated at ${_two(updated.hour)}:${_two(updated.minute)}';
  }

  static String greeting(DateTime now) => now.hour < 12
      ? 'Good morning'
      : (now.hour < 17 ? 'Good afternoon' : 'Good evening');

  /// `Rudo Moyo` -> `RM`, `Tariro M.` -> `TM`.
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : ''))
        .toUpperCase();
  }

  /// `0:42`.
  static String countdown(Duration d) {
    final s = d.inSeconds < 0 ? 0 : d.inSeconds;
    return '${s ~/ 60}:${_two(s % 60)}';
  }

  static String fileSize(int bytes) => bytes >= 1 << 20
      ? '${(bytes / (1 << 20)).toStringAsFixed(1)} MB'
      : '${(bytes / 1024).round()} KB';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
