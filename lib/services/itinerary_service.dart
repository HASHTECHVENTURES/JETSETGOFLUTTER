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
  static List<ItineraryItem> getItineraryForTrip(
    List<ItineraryItem> items,
    String tripId,
  ) {
    return items.where((item) => item.tripId == tripId).toList()
      ..sort((a, b) {
        // Sort by date, then by time if available
        final dateCompare = a.date.compareTo(b.date);
        if (dateCompare != 0) return dateCompare;
        if (a.time != null && b.time != null) {
          return a.time!.compareTo(b.time!);
        }
        return 0;
      });
  }

  /// Groups itinerary items by date
  static Map<DateTime, List<ItineraryItem>> groupByDate(
    List<ItineraryItem> items,
  ) {
    final Map<DateTime, List<ItineraryItem>> grouped = {};
    for (var item in items) {
      final date = DateTime(item.date.year, item.date.month, item.date.day);
      grouped.putIfAbsent(date, () => []).add(item);
    }
    return grouped;
  }
}


