/// Trip Participant Model
/// 
/// Represents a user who is participating in a trip.
/// Used for collaborative trip planning and expense splitting.
/// 
/// Properties:
/// - id: Unique identifier for the participant
/// - name: Display name of the participant
/// - email: Email address for invitations and notifications
/// - avatarUrl: Optional profile picture URL
/// - canEdit: Whether this participant can edit trip details
/// - isOwner: Whether this participant is the trip creator
class TripParticipant {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool canEdit;
  final bool isOwner;

  TripParticipant({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.canEdit = false,
    this.isOwner = false,
  });
}

/// Trip Model
/// 
/// Core data model representing a travel trip/plan.
/// Contains all trip information including dates, budget, participants,
/// and places to visit.
/// 
/// Properties:
/// - id: Unique trip identifier
/// - name: Trip name/title
/// - destination: Main destination location
/// - startDate/endDate: Trip duration
/// - imageUrl: Cover image for the trip
/// - budget: Total budget allocated for the trip
/// - isShared: Whether trip is shared with other users
/// - location: Geographic location (for map display)
/// - participants: List of users participating in the trip
/// - placesToVisit: List of planned destinations/attractions
/// - placesVisited: List of already visited places
/// 
/// Computed Properties:
/// - totalDays: Total duration of the trip in days
/// - daysRemaining: Days remaining until trip ends (0 if past)
/// - placesVisitedCount: Number of places already visited
/// - placesRemainingCount: Number of places still to visit
class Trip {
  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String? imageUrl;
  final double budget;
  final bool isShared;
  final String? location;
  final List<TripParticipant> participants;
  final List<String> placesToVisit; // List of planned places
  final List<String> placesVisited; // List of visited places

  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.imageUrl,
    this.budget = 0.0,
    this.isShared = false,
    this.location,
    this.participants = const [],
    this.placesToVisit = const [],
    this.placesVisited = const [],
  });

  /// Calculate total trip duration in days (inclusive of start and end dates)
  int get totalDays => endDate.difference(startDate).inDays + 1;
  
  /// Calculate days remaining until trip ends
  /// Returns totalDays if trip hasn't started, 0 if trip has ended
  int get daysRemaining {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return totalDays;
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays + 1;
  }
  
  /// Get count of places already visited
  int get placesVisitedCount => placesVisited.length;
  
  /// Get count of places still remaining to visit
  int get placesRemainingCount => placesToVisit.length - placesVisited.length;

  /// Create a copy of this trip with updated fields
  /// Used for immutable state updates in Provider pattern
  Trip copyWith({
    String? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    String? imageUrl,
    double? budget,
    bool? isShared,
    String? location,
    List<TripParticipant>? participants,
    List<String>? placesToVisit,
    List<String>? placesVisited,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      imageUrl: imageUrl ?? this.imageUrl,
      budget: budget ?? this.budget,
      isShared: isShared ?? this.isShared,
      location: location ?? this.location,
      participants: participants ?? this.participants,
      placesToVisit: placesToVisit ?? this.placesToVisit,
      placesVisited: placesVisited ?? this.placesVisited,
    );
  }
}
