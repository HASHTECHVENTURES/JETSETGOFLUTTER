import 'package:flutter/foundation.dart';
import '../models/photo.dart';

class PhotoProvider extends ChangeNotifier {
  final List<Photo> _photos = [];

  List<Photo> get photos => _photos;

  // Get photos for a specific trip
  List<Photo> getPhotosForTrip(String tripId) {
    return _photos
        .where((photo) => photo.tripId == tripId)
        .toList()
      ..sort((a, b) => b.capturedDate.compareTo(a.capturedDate));
  }

  // Get favorite photos
  List<Photo> get favoritePhotos {
    return _photos.where((photo) => photo.isFavorite).toList()
      ..sort((a, b) => b.capturedDate.compareTo(a.capturedDate));
  }

  // Get recent photos (last 20)
  List<Photo> get recentPhotos {
    final sorted = List<Photo>.from(_photos)
      ..sort((a, b) => b.capturedDate.compareTo(a.capturedDate));
    return sorted.take(20).toList();
  }

  // Add a photo
  void addPhoto(Photo photo) {
    _photos.add(photo);
    notifyListeners();
  }

  // Add multiple photos at once
  void addPhotos(List<Photo> photos) {
    _photos.addAll(photos);
    notifyListeners();
  }

  // Remove a photo
  void removePhoto(String id) {
    _photos.removeWhere((photo) => photo.id == id);
    notifyListeners();
  }

  // Toggle favorite status
  void toggleFavorite(String id) {
    final index = _photos.indexWhere((photo) => photo.id == id);
    if (index != -1) {
      _photos[index] = _photos[index].copyWith(
        isFavorite: !_photos[index].isFavorite,
      );
      notifyListeners();
    }
  }

  // Update photo caption
  void updatePhotoCaption(String id, String? caption) {
    final index = _photos.indexWhere((photo) => photo.id == id);
    if (index != -1) {
      _photos[index] = _photos[index].copyWith(caption: caption);
      notifyListeners();
    }
  }

  // Get photo count for a trip
  int getPhotoCountForTrip(String tripId) {
    return _photos.where((photo) => photo.tripId == tripId).length;
  }
}

