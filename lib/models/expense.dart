/// Expense Split Model
/// 
/// Represents how an expense is split among trip participants.
/// Similar to Splitwise functionality - tracks who owes what amount.
/// 
/// Properties:
/// - oderId: Order/expense ID this split belongs to (typo: should be orderId)
/// - participantId: ID of the participant who owes this amount
/// - participantName: Display name of the participant
/// - amount: Amount this participant owes
/// - isPaid: Whether this participant has paid their share
class ExpenseSplit {
  final String oderId; // TODO: Fix typo - should be orderId
  final String participantId;
  final String participantName;
  final double amount;
  final bool isPaid;

  ExpenseSplit({
    required this.oderId,
    required this.participantId,
    required this.participantName,
    required this.amount,
    this.isPaid = false,
  });

  /// Create a copy with updated fields
  ExpenseSplit copyWith({
    String? oderId,
    String? participantId,
    String? participantName,
    double? amount,
    bool? isPaid,
  }) {
    return ExpenseSplit(
      oderId: oderId ?? this.oderId,
      participantId: participantId ?? this.participantId,
      participantName: participantName ?? this.participantName,
      amount: amount ?? this.amount,
      isPaid: isPaid ?? this.isPaid,
    );
  }
}

/// Expense Model
/// 
/// Represents a travel expense entry.
/// Can be linked to a trip and split among participants.
/// 
/// Properties:
/// - id: Unique expense identifier
/// - tripId: Optional link to a trip (null for standalone expenses)
/// - title: Expense description/name
/// - date: Date when expense occurred
/// - amount: Expense amount
/// - category: Expense category ('Food & drinks', 'Transport', 'Stay', 'Activity', 'Other')
/// - currency: Currency code (default: 'USD')
/// - notes: Optional additional notes
/// - paymentMethod: How payment was made (Cash, Credit Card, etc.)
/// - tags: Optional tags for organization
/// - createdAt: Timestamp when expense was created
/// - paidById/paidByName: Who paid for this expense
/// - splits: List of ExpenseSplit objects for split expenses
/// - isSplit: Whether this expense is split among participants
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
  final String? paidById; // Who paid for this expense
  final String? paidByName;
  final List<ExpenseSplit> splits; // Splitwise-like splitting
  final bool isSplit; // Whether this expense is split among participants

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
    this.paidById,
    this.paidByName,
    this.splits = const [],
    this.isSplit = false,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create a copy with updated fields
  /// Used for immutable state updates in Provider pattern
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
    String? paidById,
    String? paidByName,
    List<ExpenseSplit>? splits,
    bool? isSplit,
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
      paidById: paidById ?? this.paidById,
      paidByName: paidByName ?? this.paidByName,
      splits: splits ?? this.splits,
      isSplit: isSplit ?? this.isSplit,
    );
  }
}

