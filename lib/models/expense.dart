class Expense {
  final String id;
  final String? tripId; // Link expense to a trip
  final String title;
  final DateTime date;
  final double amount;
  final String category; // 'Lodging', 'Dining', 'Flights', etc.
  final String currency; // USD, EUR, etc.
  final String? notes; // Additional notes
  final String? paymentMethod; // Cash, Credit Card, etc.
  final List<String> tags; // Tags for better organization
  final DateTime createdAt; // When expense was created

  Expense({
    required this.id,
    this.tripId,
    required this.title,
    required this.date,
    required this.amount,
    required this.category,
    this.currency = 'USD',
    this.notes,
    this.paymentMethod,
    this.tags = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Expense copyWith({
    String? id,
    String? tripId,
    String? title,
    DateTime? date,
    double? amount,
    String? category,
    String? currency,
    String? notes,
    String? paymentMethod,
    List<String>? tags,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      title: title ?? this.title,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}


