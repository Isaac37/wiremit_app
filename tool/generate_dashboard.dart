// Generates assets/mock/dashboard.json: the brief's sample customer, balance
// and card, plus 1,000 seeded activity items.
//
// Run from the project root:  dart run tool/generate_dashboard.dart
//
// The seed is fixed, so every run produces the same file.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

const seed = 4417;
const count = 1000;

/// Newest item: matches the wireframe's "Tariro M., Today 08:12" (Harare,
/// UTC+2). The repository shifts all dates so this one lands on today.
final newest = DateTime.utc(2026, 12, 15, 6, 12);

// Who the customer sends money to back home.
const family = [
  'Tariro M.', 'Tendai M.', 'Farai C.', 'Chipo N.', 'Kudzai M.', 'Nyasha D.',
  'Tatenda M.', 'Rumbidzai S.', 'Tinashe G.', 'Mai Rudo', 'Baba Moyo',
  'Gogo Moyo', 'Sekuru Tafadzwa', 'Ruvimbo K.', 'Blessing T.',
];

// Who sends money in (top-ups and transfers to the customer).
const incoming = [
  ('Salary: Acme Care Ltd', 'Salary'),
  ('Bank top-up', 'Top-up from bank'),
  ('Card top-up', 'Top-up from debit card'),
  ('Tendai M.', 'Transfer received'),
  ('Refund: OK Zimbabwe', 'Refund'),
];

// Card payments and bills.
const merchants = [
  ('OK Zimbabwe', 'Groceries'),
  ('TM Pick n Pay', 'Groceries'),
  ('Spar Avondale', 'Groceries'),
  ('ZESA Prepaid', 'Electricity'),
  ('Econet', 'Airtime'),
  ('NetOne', 'Airtime'),
  ('ZINWA', 'Water bill'),
  ('Hartzell High School', 'School fees'),
  ('Avenues Clinic', 'Medical'),
  ('Zuva Petroleum', 'Fuel'),
  ('Chicken Inn', 'Food'),
  ('Netflix', 'Subscription'),
];

void main() {
  final r = Random(seed);
  final items = <Map<String, Object>>[];
  var at = newest;

  for (var i = 0; i < count; i++) {
    final String who, what, direction;
    final int cents;

    if (i == 0) {
      // The wireframe's example row.
      (who, what, direction, cents) = ('Tariro M.', 'Transfer sent', 'out', 10000);
    } else {
      final kind = r.nextDouble();
      if (kind < 0.45) {
        who = family[r.nextInt(family.length)];
        what = 'Transfer sent';
        direction = 'out';
        cents = _round(r, 20, 300, step: 500); // $20 to $300, in $5 steps
      } else if (kind < 0.85) {
        final m = merchants[r.nextInt(merchants.length)];
        (who, what) = m;
        direction = 'out';
        cents = _round(r, 2, 150, step: 1); // any cents
      } else {
        final m = incoming[r.nextInt(incoming.length)];
        (who, what) = m;
        direction = 'in';
        cents = _round(r, 50, 1500, step: 1000); // $50 to $1,500, in $10 steps
      }
    }

    items.add({
      'id': 'act_${(i + 1).toString().padLeft(4, '0')}',
      'counterparty': who,
      'description': what,
      'amount_minor': cents,
      'currency': 'USD',
      'direction': direction,
      'status': _status(r, i),
      'created_at': at.toIso8601String(),
    });

    // Next item is 1 to 18 hours older: about 1,000 items over ~13 months.
    at = at.subtract(Duration(minutes: 60 + r.nextInt(17 * 60)));
  }

  final dashboard = {
    'customer': {
      'first_name': 'Rudo',
      'last_name': 'Moyo',
      'phone_masked': '+263 77 *** 4567',
    },
    'balance': {
      'available_minor': 124050, // USD 1,240.50
      'currency': 'USD',
      'updated_at': newest.toIso8601String(),
    },
    'card': {
      'id': 'card_4417',
      'product_name': 'Wiremit Visa',
      'last4': '4417',
      'expiry_month': 8,
      'expiry_year': 2029,
      'holder_name': 'RUDO MOYO',
    },
    'activity': items,
  };

  final out = File('assets/mock/dashboard.json')..createSync(recursive: true);
  out.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(dashboard));
  stdout.writeln('Wrote ${items.length} activity items to ${out.path}');
}

/// A random amount in cents between [lo] and [hi] dollars, rounded to [step] cents.
int _round(Random r, int lo, int hi, {required int step}) {
  final cents = (lo + r.nextDouble() * (hi - lo)) * 100;
  return max(step, (cents / step).round() * step);
}

/// The newest few can still be pending; older ones are mostly paid.
String _status(Random r, int i) {
  if (i == 0) return 'pending';
  final x = r.nextDouble();
  if (i < 5 && x < 0.5) return 'pending';
  if (x < 0.04) return 'failed';
  if (x < 0.07) return 'cancelled';
  return 'paid';
}
