class BookingStore {
  static final List<Map<String, dynamic>> bookings = [];

  static void addBooking({
    required String hall,
    required String date,
    required String time,
    required List<String> addons,
    required double total,
    required double hallPrice,
  }) {
    bookings.add({
      'hall': hall,
      'date': date,
      'time': time,
      'status': 'Upcoming',
      'addons': addons,
      'total': total,
      'hallPrice': hallPrice,
    });
  }
}