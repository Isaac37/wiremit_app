import '../domain/models.dart';

/// JSON (snake_case, cents, ISO-8601 UTC) -> domain models. The only place
/// that knows the wire format.
class BadData implements Exception {
  BadData(this.field);
  final String field;
  @override
  String toString() => 'Bad dashboard data: "$field"';
}

T _get<T>(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is! T) throw BadData(key);
  return v;
}

Customer customerFromJson(Map<String, dynamic> j) =>
    Customer(_get(j, 'first_name'), _get(j, 'last_name'), _get(j, 'phone_masked'));

PaymentCard cardFromJson(Map<String, dynamic> j) => PaymentCard(
      id: _get(j, 'id'),
      name: _get(j, 'product_name'),
      last4: _get(j, 'last4'),
      month: _get(j, 'expiry_month'),
      year: _get(j, 'expiry_year'),
      holder: _get(j, 'holder_name'),
    );

Activity activityFromJson(Map<String, dynamic> j) {
  final int cents = _get(j, 'amount_minor');
  return Activity(
    id: _get(j, 'id'),
    who: _get(j, 'counterparty'),
    what: _get(j, 'description'),
    amount: Money(_get(j, 'direction') == 'in' ? cents : -cents, _get(j, 'currency')),
    status: ActivityStatus.values.byName(_get(j, 'status')),
    at: DateTime.parse(_get(j, 'created_at')),
  );
}

Dashboard dashboardFromJson(Map<String, dynamic> j) {
  final Map<String, dynamic> balance = _get(j, 'balance');
  return Dashboard(
    customer: customerFromJson(_get(j, 'customer')),
    balance: Money(_get(balance, 'available_minor'), _get(balance, 'currency')),
    updatedAt: DateTime.parse(_get(balance, 'updated_at')),
    card: cardFromJson(_get(j, 'card')),
    activity: [for (final a in _get<List<dynamic>>(j, 'activity')) activityFromJson(a as Map<String, dynamic>)]
      ..sort((a, b) => b.at.compareTo(a.at)),
  );
}
