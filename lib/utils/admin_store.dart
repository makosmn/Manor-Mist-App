class AdminStore {
  static List<Map<String, dynamic>> users = [
    {'name': 'Hatsune Miku',  'role': 'User', 'dateBooking': '9/5/2026',  'hallBooking': 'Momentum Hall',     'paymentStatus': 'Paid'},
    {'name': 'Kim Dokja',     'role': 'User', 'dateBooking': '-',         'hallBooking': '-',                 'paymentStatus': '-'},
    {'name': 'Han Jisung',    'role': 'User', 'dateBooking': '-',         'hallBooking': '-',                 'paymentStatus': '-'},
    {'name': 'Jang Wonyoung', 'role': 'User', 'dateBooking': '-',         'hallBooking': '-',                 'paymentStatus': '-'},
    {'name': 'Jay Z',         'role': 'User', 'dateBooking': '4/7/2026',  'hallBooking': 'Meadow Hall',       'paymentStatus': 'Pending'},
    {'name': 'Taylor Swift',  'role': 'User', 'dateBooking': '13/4/2026', 'hallBooking': 'Grand Glass House', 'paymentStatus': 'Pending'},
  ];

  static List<Map<String, dynamic>> bookings = [
    {'id': '#225', 'hall': 'Momentum Hall',     'user': 'Hatsune Miku', 'date': '9/5/2026',  'status': 'Confirmed', 'payment': 'RM 550',  'paymentStatus': 'Paid'},
    {'id': '#226', 'hall': 'Meadow Hall',       'user': 'Jay Z',        'date': '4/7/2026',  'status': 'Cancelled', 'payment': 'RM 150',  'paymentStatus': 'Pending'},
    {'id': '#227', 'hall': 'Grand Glass House', 'user': 'Taylor Swift', 'date': '13/4/2026', 'status': 'Upcoming',  'payment': 'RM 5000', 'paymentStatus': 'Pending'},
  ];

  static int get activeBookingsCount =>
      bookings.where((b) => b['status'] != 'Cancelled').length;

  static int get usersCount => users.length;
}