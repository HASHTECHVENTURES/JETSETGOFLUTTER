import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../models/itinerary_item.dart';
import '../services/trip_service.dart';
import '../services/itinerary_service.dart';

class TripProvider extends ChangeNotifier {
  // Start with empty trips list - users will create their own
  List<Trip> _trips = [];
  List<ItineraryItem> _itineraryItems = [];

  List<Trip> get trips => _trips;
  List<ItineraryItem> get itineraryItems => _itineraryItems;

  // Use service for filtering
  List<Trip> get upcomingTrips => TripService.getUpcomingTrips(_trips);
  List<Trip> get pastTrips => TripService.getPastTrips(_trips);
  List<Trip> get sharedTrips => TripService.getSharedTrips(_trips);

  // Get itinerary for a specific trip using service
  List<ItineraryItem> getItineraryForTrip(String tripId) {
    return ItineraryService.getItineraryForTrip(_itineraryItems, tripId);
  }

  void addTrip(Trip trip) {
    // Validate using service
    if (TripService.validateTrip(
      name: trip.name,
      destination: trip.destination,
      startDate: trip.startDate,
      endDate: trip.endDate,
    )) {
      _trips.add(trip);
      notifyListeners();
    }
  }

  void removeTrip(String id) {
    _trips.removeWhere((trip) => trip.id == id);
    // Also remove associated itinerary items
    _itineraryItems.removeWhere((item) => item.tripId == id);
    notifyListeners();
  }

  void addItineraryItem(ItineraryItem item) {
    // Validate using service
    if (ItineraryService.validateItineraryItem(
      title: item.title,
      date: item.date,
    )) {
      _itineraryItems.add(item);
      notifyListeners();
    }
  }

  void removeItineraryItem(String id) {
    _itineraryItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Trip? getTripById(String id) {
    try {
      return _trips.firstWhere((trip) => trip.id == id);
    } catch (e) {
      return null;
    }
  }

  // Calculate total budget from all trips
  double get totalBudget {
    return _trips.fold(0.0, (sum, trip) => sum + trip.budget);
  }

  // Calculate total budget from upcoming trips only
  double get upcomingTripsBudget {
    return upcomingTrips.fold(0.0, (sum, trip) => sum + trip.budget);
  }
}


