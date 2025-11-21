class Trip {
  final String id;
  final String name;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String? imageUrl;
  final bool isShared;
  final String? location;
  final double budget; // Budget for this trip

  Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.imageUrl,
    this.isShared = false,
    this.location,
    this.budget = 0.0,
  });

  Trip copyWith({
    String? id,
    String? name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    String? imageUrl,
    bool? isShared,
    String? location,
    double? budget,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      imageUrl: imageUrl ?? this.imageUrl,
      isShared: isShared ?? this.isShared,
      location: location ?? this.location,
      budget: budget ?? this.budget,
    );
  }
}

