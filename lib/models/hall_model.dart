class HallModel {
  final String id;
  final String name;
  final int capacity;
  final double pricePerHour;
  final String imageUrl;
  final List<String> amenities;

  HallModel({
    required this.id,
    required this.name,
    required this.capacity,
    required this.pricePerHour,
    required this.imageUrl,
    required this.amenities,
  });

  factory HallModel.fromMap(Map<String, dynamic> map, String docId) {
    return HallModel(
      id: docId,
      name: map['name'] ?? '',
      capacity: map['capacity'] ?? 0,
      pricePerHour: (map['pricePerHour'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      amenities: List<String>.from(map['amenities'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'capacity': capacity,
    'pricePerHour': pricePerHour,
    'imageUrl': imageUrl,
    'amenities': amenities,
  };
}