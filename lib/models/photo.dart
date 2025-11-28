class Photo {
  final String id;
  final String tripId; // Link photo to a trip
  final String imagePath; // Local file path or URL
  final DateTime capturedDate;
  final String? location; // Location where photo was taken
  final String? caption; // Optional caption/description
  final bool isFavorite;

  Photo({
    required this.id,
    required this.tripId,
    required this.imagePath,
    required this.capturedDate,
    this.location,
    this.caption,
    this.isFavorite = false,
  });

  Photo copyWith({
    String? id,
    String? tripId,
    String? imagePath,
    DateTime? capturedDate,
    String? location,
    String? caption,
    bool? isFavorite,
  }) {
    return Photo(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      imagePath: imagePath ?? this.imagePath,
      capturedDate: capturedDate ?? this.capturedDate,
      location: location ?? this.location,
      caption: caption ?? this.caption,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}


