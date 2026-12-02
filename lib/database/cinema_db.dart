import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final CinemaDatabase instance = CinemaDatabase._internal();

  static const int firstBookingNumber = 2001;

  // Version 2 added the booking_items table.
  static const int databaseVersion = 2;

  static Database? _database;

  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      return cachedDatabase;
    }
    final Database db = await _initDB('cinema_data.db');
    _database = db;
    return db;
  }

  Future<Database> _initDB(String fileName) async {
    final String folder = await getDatabasesPath();
    final String filePath = join(folder, fileName);
    final Database db = await openDatabase(
      filePath,
      version: databaseVersion,
      onConfigure: configureDatabase,
      onCreate: _createDB,
      onUpgrade: upgradeDatabase,
    );
    return db;
  }

  // Foreign keys are off by default in SQLite, so turn them on for every
  // connection.
  Future<void> configureDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> createTables(Database db, int version) async {
    await _createBookingsTable(db);
    await _createBookingItemsTable(db);
  }

  Future<void> _createBookingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createBookingItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS booking_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id INTEGER NOT NULL,
        movie_id TEXT NOT NULL,
        movie_title TEXT NOT NULL,
        unit_price REAL NOT NULL CHECK (unit_price >= 0),
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE
      )
    ''');
  }

  // Runs when a phone already has an older database. It only adds what is
  // missing, so saved bookings are kept.
  Future<void> upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createBookingItemsTable(db);
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await createTables(db, version);
    await db.insert('bookings', <String, Object?>{
      'booking_number': 2003,
      'summary': '2 x Interstellar',
      'total': 19.00,
      'date': '21/11/2026 19:10',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 2002,
      'summary': '1 x Jumanji: Welcome to the Jungle',
      'total': 8.50,
      'date': '14/11/2026 16:40',
    });
    await db.insert('bookings', <String, Object?>{
      'booking_number': 2001,
      'summary': '3 x Road to Ninja: Naruto the Movie',
      'total': 24.00,
      'date': '07/11/2026 17:55',
    });
  }

  // Saves the booking and its items together. If any item fails, the
  // transaction is rolled back and nothing is saved.
  Future<int> insertBooking(Booking booking) async {
    final Database db = await database;
    final int id = await db.transaction<int>((Transaction txn) async {
      final int bookingId = await txn.insert('bookings', booking.toMap());
      for (final BookingItem item in booking.items) {
        await txn.insert('booking_items', item.toMap(bookingId));
      }
      return bookingId;
    });
    return id;
  }

  Future<List<BookingItem>> getItemsForBooking(int bookingId) async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.query(
      'booking_items',
      where: 'booking_id = ?',
      whereArgs: [bookingId],
      orderBy: 'id ASC',
    );
    final List<BookingItem> items = [];
    for (final Map<String, Object?> row in records) {
      items.add(BookingItem.fromMap(row));
    }
    return items;
  }

  Future<List<Booking>> getAllBookings() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.query(
      'bookings',
      orderBy: 'booking_number DESC',
    );
    final List<Booking> bookings = [];
    for (final Map<String, Object?> row in records) {
      final int bookingId = row['id'] as int;
      final List<BookingItem> items = await getItemsForBooking(bookingId);
      bookings.add(Booking.fromMap(row, items: items));
    }
    return bookings;
  }

  Future<int> getNextBookingNumber() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.rawQuery(
      'SELECT MAX(booking_number) as max_num FROM bookings',
    );
    if (records.isEmpty) {
      return firstBookingNumber;
    }
    final Object? maxValue = records[0]['max_num'];
    if (maxValue == null) {
      return firstBookingNumber;
    }
    final int currentMax = maxValue as int;
    return currentMax + 1;
  }

  Future<void> close() async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      await cachedDatabase.close();
      _database = null;
    }
  }
}
