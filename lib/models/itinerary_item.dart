/// Itinerary Item Model
/// 
/// Represents a single item in a trip's itinerary (e.g., flight, hotel, activity).
/// Supports drag-and-drop reordering and completion tracking.
/// 
/// Properties:
/// - id: Unique identifier for this itinerary item
/// - tripId: ID of the trip this item belongs to
/// - title: Name/title of the itinerary item
/// - description: Optional detailed description
/// - dateTime: Date and time when this item occurs
/// - location: Location/address where this item takes place
/// - category: Optional category classification
/// - time: Optional time string (display format)
/// - type: Type of item ('flight', 'hotel', 'activity', 'transport', 'food', 'sightseeing', 'other')
/// - photos: List of photo URLs associated with this item
/// - notes: Optional additional notes
/// - latitude/longitude: GPS coordinates for map display
/// - order: Display order for drag-and-drop reordering (0-based)
/// - isCompleted: Whether this item has been completed
class ItineraryItem {
  final String id;
  final String tripId;
  final String title;
  final String? description;
  final DateTime dateTime;
  final String? location;
  final String? category;
  final String? time;
  final String type; // 'flight', 'hotel', 'activity', 'transport', 'food', 'sightseeing', 'other'
  final List<String> photos;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final int order; // For drag & drop reordering
  final bool isCompleted;

  ItineraryItem({
    required this.id,
    required this.tripId,
    required this.title,
    this.description,
    required this.dateTime,
    this.location,
    this.category,
    this.time,
    this.type = 'activity',
    this.photos = const [],
    this.notes,
    this.latitude,
    this.longitude,
    this.order = 0,
    this.isCompleted = false,
  });

  /// Create a copy with updated fields
  /// Used for immutable state updates and reordering
  ItineraryItem copyWith({
    String? id,
    String? tripId,
    String? title,
    String? description,
    DateTime? dateTime,
    String? location,
    String? category,
    String? time,
    String? type,
    List<String>? photos,
    String? notes,
    double? latitude,
    double? longitude,
    int? order,
    bool? isCompleted,
  }) {
    return ItineraryItem(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      category: category ?? this.category,
      time: time ?? this.time,
      type: type ?? this.type,
      photos: photos ?? this.photos,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      order: order ?? this.order,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
