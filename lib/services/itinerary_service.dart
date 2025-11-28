import '../models/itinerary_item.dart';

/// Service for managing itinerary-related business logic
class ItineraryService {
  /// Validates itinerary item data
  static bool validateItineraryItem({
    required String title,
    required DateTime date,
  }) {
    if (title.trim().isEmpty) return false;
    return true;
  }

  /// Filters itinerary items by trip
  static List<ItineraryItem> getItineraryForTrip(String tripId) {
    // This is mock data
    return _mockItinerary.where((item) => item.tripId == tripId).toList();
  }

  void addItineraryItem(ItineraryItem item) {
    _mockItinerary.add(item);
  }

  /// Groups itinerary items by date
  static Map<DateTime, List<ItineraryItem>> groupItineraryByDate(
      List<ItineraryItem> items) {
    final Map<DateTime, List<ItineraryItem>> grouped = {};
    for (final item in items) {
      final date =
          DateTime(item.dateTime.year, item.dateTime.month, item.dateTime.day);
      if (grouped[date] == null) {
        grouped[date] = [];
      }
      grouped[date]!.add(item);
    }
    return grouped;
  }
}

final List<ItineraryItem> _mockItinerary = [
  // ... mock data ...
];
