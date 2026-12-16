/// Plain domain models. No JSON and no Flutter here.
library;

class Money {
  const Money(this.cents, this.currency);
  final int cents; // integers avoid rounding errors
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money && other.cents == cents && other.currency == currency;
  @override
  int get hashCode => Object.hash(cents, currency);
}

class Customer {
  const Customer(this.firstName, this.lastName, this.maskedPhone);
  final String firstName, lastName, maskedPhone;
  String get fullName => '$firstName $lastName';
}

class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.name,
    required this.last4,
    required this.month,
    required this.year,
    required this.holder,
  });
  final String id, name, last4, holder;
  final int month, year;
}

/// Full number and CVV, fetched only after biometrics. Never printed.
class CardSecrets {
  const CardSecrets(this.pan, this.cvv);
  final String pan, cvv;
  @override
  String toString() => 'CardSecrets(redacted)';
}

enum ActivityStatus { pending, paid, failed, cancelled }

class Activity {
  const Activity({
    required this.id,
    required this.who,
    required this.what,
    required this.amount,
    required this.status,
    required this.at,
  });
  final String id, who, what;
  final Money amount; // negative = money out
  final ActivityStatus status;
  final DateTime at;
  bool get incoming => amount.cents > 0;
}

class Dashboard {
  const Dashboard({
    required this.customer,
    required this.balance,
    required this.updatedAt,
    required this.card,
    required this.activity,
  });
  final Customer customer;
  final Money balance;
  final DateTime updatedAt;
  final PaymentCard card;
  final List<Activity> activity; // newest first
}

enum IdentityStatus { notStarted, inReview, verified }

enum DocumentType {
  passport('Passport', 'Passport photo page'),
  nationalId('National ID', 'Front of your national ID'),
  licence('Licence', 'Front of your driving licence');

  const DocumentType(this.label, this.pageName);
  final String label, pageName;
}
