import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService instance = DatabaseService._init();

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('event_hall_booking.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // ── Users table ──
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user'
      )
    ''');

    // ── Halls table ──
    await db.execute('''
      CREATE TABLE halls (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        capacity INTEGER NOT NULL,
        price REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Available',
        amenities TEXT NOT NULL,
        services TEXT NOT NULL,
        image TEXT NOT NULL,
        archived INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // ── Bookings table ──
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        hallName TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        addons TEXT NOT NULL,
        totalPrice REAL NOT NULL,
        hallPrice REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'Upcoming',
        FOREIGN KEY (userId) REFERENCES users(id)
      )
    ''');

    // ── Insert default admin account ──
    await db.insert('users', {
      'name': 'Admin',
      'email': 'admin@manormist.com',
      'password': 'admin123',
      'role': 'admin',
    });

    // ── Insert default halls ──
    await db.insert('halls', {
      'name': 'Grand Glass House',
      'capacity': 500,
      'price': 5000.0,
      'status': 'Available',
      'amenities': 'Catering & Kitchen Facilities',
      'services': 'Wedding',
      'image': 'assets/images/hall1.jpg',
      'archived': 0,
    });
    await db.insert('halls', {
      'name': 'Momentum Hall',
      'capacity': 200,
      'price': 2500.0,
      'status': 'Available',
      'amenities': 'Furniture & Setup',
      'services': 'Corporate Events',
      'image': 'assets/images/hall2.jpg',
      'archived': 0,
    });
    await db.insert('halls', {
      'name': 'Meadow Hall',
      'capacity': 100,
      'price': 700.0,
      'status': 'Available',
      'amenities': 'Event Coordinator',
      'services': 'Conference',
      'image': 'assets/images/hall3.jpg',
      'archived': 0,
    });
  }

  // ─────────────────────────────────────────────
  // USER METHODS
  // ─────────────────────────────────────────────

  // Register new user
  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      // Check if email already exists
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );
      if (existing.isNotEmpty) {
        return 'Email already registered!';
      }
      await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
        'role': 'user',
      });
      return null; // null = success
    } catch (e) {
      return 'Registration failed: $e';
    }
  }

  // Login user
  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isEmpty) return null;
    return result.first;
  }

  // Get all users
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users', where: 'role = ?', whereArgs: ['user']);
  }

  // Delete user
  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ─────────────────────────────────────────────
  // HALL METHODS
  // ─────────────────────────────────────────────

  // Get all active halls
  Future<List<Map<String, dynamic>>> getHalls() async {
    final db = await database;
    return await db.query('halls', where: 'archived = ?', whereArgs: [0]);
  }

  // Get all halls including archived (for admin)
  Future<List<Map<String, dynamic>>> getAllHalls() async {
    final db = await database;
    return await db.query('halls');
  }

  // Add hall
  Future<void> addHall(Map<String, dynamic> hall) async {
    final db = await database;
    await db.insert('halls', hall);
  }

  // Update hall
  Future<void> updateHall(int id, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('halls', data, where: 'id = ?', whereArgs: [id]);
  }

  // Delete hall
  Future<void> deleteHall(int id) async {
    final db = await database;
    await db.delete('halls', where: 'id = ?', whereArgs: [id]);
  }

  // Archive/unarchive hall
  Future<void> archiveHall(int id, bool archived) async {
    final db = await database;
    await db.update(
      'halls',
      {'archived': archived ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Count active halls
  Future<int> getActiveHallCount() async {
    final db = await database;
    final result = await db.query(
        'halls', where: 'archived = ?', whereArgs: [0]);
    return result.length;
  }

  // ─────────────────────────────────────────────
  // BOOKING METHODS
  // ─────────────────────────────────────────────

  // Add booking
  Future<void> addBooking({
    required int userId,
    required String hallName,
    required String date,
    required String time,
    required List<String> addons,
    required double totalPrice,
    required double hallPrice,
  }) async {
    final db = await database;
    await db.insert('bookings', {
      'userId': userId,
      'hallName': hallName,
      'date': date,
      'time': time,
      'addons': addons.join(','),
      'totalPrice': totalPrice,
      'hallPrice': hallPrice,
      'status': 'Upcoming',
    });
  }

  // Get bookings for a user
  Future<List<Map<String, dynamic>>> getUserBookings(int userId) async {
    final db = await database;
    final results = await db.query(
      'bookings',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return results.map((b) => {
      ...b,
      'addons': (b['addons'] as String).isEmpty
          ? <String>[]
          : (b['addons'] as String).split(','),
      'hall': b['hallName'],
      'total': b['totalPrice'],
    }).toList();
  }

  // Get all bookings (admin)
  Future<List<Map<String, dynamic>>> getAllBookings() async {
    final db = await database;
    final results = await db.rawQuery('''
      SELECT bookings.*, users.name as userName
      FROM bookings
      LEFT JOIN users ON bookings.userId = users.id
      ORDER BY bookings.id DESC
    ''');
    return results.map((b) => {
      ...b,
      'addons': (b['addons'] as String).isEmpty
          ? <String>[]
          : (b['addons'] as String).split(','),
      'hall': b['hallName'],
      'total': b['totalPrice'],
      'user': b['userName'] ?? 'Unknown',
    }).toList();
  }

  // Update booking status
  Future<void> updateBookingStatus(int id, String status) async {
    final db = await database;
    await db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Update booking details
  Future<void> updateBooking(int id, Map<String, dynamic> data) async {
    final db = await database;
    if (data.containsKey('addons') && data['addons'] is List) {
      data['addons'] = (data['addons'] as List<String>).join(',');
    }
    await db.update('bookings', data, where: 'id = ?', whereArgs: [id]);
  }

  // Cancel booking
  Future<void> cancelBooking(int id) async {
    final db = await database;
    await db.update(
      'bookings',
      {'status': 'Cancelled'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Count active bookings (admin)
  Future<int> getActiveBookingCount() async {
    final db = await database;
    final result = await db.query(
      'bookings',
      where: 'status != ?',
      whereArgs: ['Cancelled'],
    );
    return result.length;
  }

  // Count total users
  Future<int> getUserCount() async {
    final db = await database;
    final result = await db.query(
        'users', where: 'role = ?', whereArgs: ['user']);
    return result.length;
  }
}