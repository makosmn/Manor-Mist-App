class BookingModel {
  final String id;
  final String hallId;
  final String hallName;
  final String userId;
  final DateTime eventDate;
  final String timeSlot;
  final List<String> addons;
  final double totalPrice;
  final String status;

  BookingModel({
    required this.id,
    required this.hallId,
    required this.hallName,
    required this.userId,
    required this.eventDate,
    required this.timeSlot,
    required this.addons,
    required this.totalPrice,
    required this.status,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String docId) {
    return BookingModel(
      id: docId,
      hallId: map['hallId'] ?? '',
      hallName: map['hallName'] ?? '',
      userId: map['userId'] ?? '',
      eventDate: DateTime.parse(map['eventDate']),
      timeSlot: map['timeSlot'] ?? '',
      addons: List<String>.from(map['addons'] ?? []),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      status: map['status'] ?? 'upcoming',
    );
  }

  Map<String, dynamic> toMap() => {
    'hallId': hallId,
    'hallName': hallName,
    'userId': userId,
    'eventDate': eventDate.toIso8601String(),
    'timeSlot': timeSlot,
    'addons': addons,
    'totalPrice': totalPrice,
    'status': status,
  };
}