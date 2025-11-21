class TripShare {
  final String id;
  final String tripId;
  final String sharedWithUserId; // User ID or email of person shared with
  final String sharedWithUserName; // Name of person shared with
  final String sharedWithUserEmail; // Email of person shared with
  final DateTime sharedAt;
  final bool canEdit; // Whether shared user can edit trip

  TripShare({
    required this.id,
    required this.tripId,
    required this.sharedWithUserId,
    required this.sharedWithUserName,
    required this.sharedWithUserEmail,
    DateTime? sharedAt,
    this.canEdit = false,
  }) : sharedAt = sharedAt ?? DateTime.now();

  TripShare copyWith({
    String? id,
    String? tripId,
    String? sharedWithUserId,
    String? sharedWithUserName,
    String? sharedWithUserEmail,
    DateTime? sharedAt,
    bool? canEdit,
  }) {
    return TripShare(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      sharedWithUserId: sharedWithUserId ?? this.sharedWithUserId,
      sharedWithUserName: sharedWithUserName ?? this.sharedWithUserName,
      sharedWithUserEmail: sharedWithUserEmail ?? this.sharedWithUserEmail,
      sharedAt: sharedAt ?? this.sharedAt,
      canEdit: canEdit ?? this.canEdit,
    );
  }
}

