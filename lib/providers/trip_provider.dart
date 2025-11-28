/// Trip Provider
/// 
/// State management provider for trips and itinerary items.
/// Uses Provider pattern with ChangeNotifier for reactive state updates.
/// 
/// Responsibilities:
/// - Manage trip CRUD operations (create, read, update, delete)
/// - Manage itinerary items for trips
/// - Handle trip participant management
/// - Track places visited/to visit
/// - Support drag-and-drop reordering of itinerary items
/// 
/// Usage:
/// ```dart
/// final tripProvider = Provider.of<TripProvider>(context);
/// final trips = tripProvider.trips;
/// tripProvider.addTrip(newTrip);
/// ```

import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../models/itinerary_item.dart';
import '../services/trip_service.dart';
import '../services/itinerary_service.dart';

class TripProvider with ChangeNotifier {
  // Private lists to store trips and itinerary items
  // In production, these would be loaded from a backend service
  final List<Trip> _trips = [
    // Mock Data - Replace with actual data loading from service
  ];
  final List<ItineraryItem> _itineraryItems = [
    // Mock Data - Replace with actual data loading from service
  ];

  List<Trip> get trips => _trips;
  List<Trip> get upcomingTrips =>
      _trips.where((trip) => trip.endDate.isAfter(DateTime.now())).toList();
  List<Trip> get pastTrips =>
      _trips.where((trip) => trip.endDate.isBefore(DateTime.now())).toList();
  List<Trip> get sharedTrips => _trips.where((trip) => trip.isShared).toList();

  double get upcomingTripsBudget {
    return upcomingTrips.fold(0.0, (sum, trip) => sum + trip.budget);
  }

  Trip getTripById(String id) {
    return _trips.firstWhere((trip) => trip.id == id,
        orElse: () => Trip(
              id: '',
              name: 'Not Found',
              destination: '',
              startDate: DateTime.now(),
              endDate: DateTime.now(),
            ));
  }

  List<ItineraryItem> getItineraryForTrip(String tripId) {
    final items = _itineraryItems.where((item) => item.tripId == tripId).toList();
    items.sort((a, b) {
      // First sort by date
      final dateCompare = a.dateTime.compareTo(b.dateTime);
      if (dateCompare != 0) return dateCompare;
      // Then by order within the same date
      return a.order.compareTo(b.order);
    });
    return items;
  }

  void addTrip(Trip trip) {
    _trips.add(trip);
    notifyListeners();
  }

  void updateTrip(Trip trip) {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index != -1) {
      _trips[index] = trip;
      notifyListeners();
    }
  }

  void addItineraryItem(ItineraryItem item) {
    _itineraryItems.add(item);
    notifyListeners();
  }

  void updateItineraryItem(ItineraryItem item) {
    final index = _itineraryItems.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _itineraryItems[index] = item;
      notifyListeners();
    }
  }

  void removeItineraryItem(String tripId, String itemId) {
    _itineraryItems
        .removeWhere((item) => item.tripId == tripId && item.id == itemId);
    notifyListeners();
  }

  // Reorder itinerary items (drag & drop)
  void reorderItineraryItems(String tripId, int oldIndex, int newIndex) {
    final items = getItineraryForTrip(tripId);
    if (oldIndex < 0 || oldIndex >= items.length || newIndex < 0 || newIndex >= items.length) {
      return;
    }
    
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    
    // Update order for all items
    for (int i = 0; i < items.length; i++) {
      final updatedItem = items[i].copyWith(order: i);
      final globalIndex = _itineraryItems.indexWhere((it) => it.id == updatedItem.id);
      if (globalIndex != -1) {
        _itineraryItems[globalIndex] = updatedItem;
      }
    }
    notifyListeners();
  }

  // Toggle itinerary item completion
  void toggleItineraryItemCompletion(String tripId, String itemId) {
    final index = _itineraryItems.indexWhere((item) => item.id == itemId && item.tripId == tripId);
    if (index != -1) {
      final item = _itineraryItems[index];
      final isCompleted = !item.isCompleted;
      _itineraryItems[index] = item.copyWith(isCompleted: isCompleted);
      
      // Also update trip statistics
      if (isCompleted && item.location != null) {
        markPlaceAsVisited(tripId, item.location!);
      } else if (!isCompleted && item.location != null) {
        // Optional: Unmark place as visited if item is unchecked
        // For now, we keep it simple and only add to visited
      }
      
      notifyListeners();
    }
  }

  // Add participant to trip
  void addParticipantToTrip(String tripId, TripParticipant participant) {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final updatedParticipants = List<TripParticipant>.from(trip.participants)
        ..add(participant);
      _trips[index] = trip.copyWith(
        participants: updatedParticipants,
        isShared: true,
      );
      notifyListeners();
    }
  }

  // Remove participant from trip
  void removeParticipantFromTrip(String tripId, String participantId) {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      final updatedParticipants = trip.participants
          .where((p) => p.id != participantId)
          .toList();
      _trips[index] = trip.copyWith(
        participants: updatedParticipants,
        isShared: updatedParticipants.isNotEmpty,
      );
      notifyListeners();
    }
  }

  // Mark place as visited
  void markPlaceAsVisited(String tripId, String place) {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      if (!trip.placesVisited.contains(place)) {
        final updatedVisited = List<String>.from(trip.placesVisited)..add(place);
        _trips[index] = trip.copyWith(placesVisited: updatedVisited);
        notifyListeners();
      }
    }
  }

  // Add place to visit
  void addPlaceToVisit(String tripId, String place) {
    final index = _trips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      final trip = _trips[index];
      if (!trip.placesToVisit.contains(place)) {
        final updatedPlaces = List<String>.from(trip.placesToVisit)..add(place);
        _trips[index] = trip.copyWith(placesToVisit: updatedPlaces);
        notifyListeners();
      }
    }
  }
}
