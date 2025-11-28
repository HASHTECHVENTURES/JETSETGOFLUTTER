import '../models/trip.dart';

/// Service for managing trip-related business logic
/// Separates business logic from UI providers
class TripService {
  /// Validates trip data before creation
  static bool validateTrip({
    required String name,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    if (name.trim().isEmpty) return false;
    if (destination.trim().isEmpty) return false;
    if (startDate.isAfter(endDate)) return false;
    // Allow both past and future trips - no date restriction
    return true;
  }

  /// Filters trips by date (upcoming)
  static List<Trip> getUpcomingTrips(List<Trip> trips) {
    final now = DateTime.now();
    return trips
        .where((trip) =>
            trip.startDate.isAfter(now.subtract(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
  }

  /// Filters trips by date (past)
  static List<Trip> getPastTrips(List<Trip> trips) {
    final now = DateTime.now();
    return trips
        .where((trip) =>
            trip.endDate.isBefore(now.subtract(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.endDate.compareTo(a.endDate));
  }

  /// Filters shared trips
  static List<Trip> getSharedTrips(List<Trip> trips) {
    return trips.where((trip) => trip.isShared).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  /// Calculates trip duration in days
  static int getTripDuration(Trip trip) {
    return trip.endDate.difference(trip.startDate).inDays + 1;
  }

  /// Checks if trip is currently active
  static bool isTripActive(Trip trip) {
    final now = DateTime.now();
    return now.isAfter(trip.startDate.subtract(const Duration(days: 1))) &&
        now.isBefore(trip.endDate.add(const Duration(days: 1)));
  }
}
