class ItineraryItem {
  final String id;
  final String tripId;
  final String title;
  final String? description;
  final DateTime date;
  final String? time;
  final String? location;

  ItineraryItem({
    required this.id,
    required this.tripId,
    required this.title,
    this.description,
    required this.date,
    this.time,
    this.location,
  });
}

