import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: CinemaDatabase.databaseVersion,
        onConfigure: CinemaDatabase.instance.configureDatabase,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  const BookingItem interstellarItem = BookingItem(
    movieId: 'interstellar',
    movieTitle: 'Interstellar',
    unitPrice: 9.50,
    quantity: 2,
  );
  const BookingItem jumanjiItem = BookingItem(
    movieId: 'jumanji',
    movieTitle: 'Jumanji: Welcome to the Jungle',
    unitPrice: 8.50,
    quantity: 1,
  );

  Booking buildBooking(int bookingNumber, String summary, double total) {
    return Booking(
      bookingNumber: bookingNumber,
      summary: summary,
      total: total,
      date: '01/12/2026 19:00',
    );
  }

  test('insertBooking saves a booking and returns its id', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      buildBooking(2001, '2 x Interstellar', 19.00),
    );
    expect(id, greaterThan(0));

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '2 x Interstellar');
    expect(bookings[0].total, 19.00);
  });

  test('getAllBookings returns the newest booking number first', () async {
    await CinemaDatabase.instance.insertBooking(
      buildBooking(2001, 'First', 8.50),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(2003, 'Third', 9.50),
    );
    await CinemaDatabase.instance.insertBooking(
      buildBooking(2002, 'Second', 8.00),
    );

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings[0].bookingNumber, 2003);
    expect(bookings[1].bookingNumber, 2002);
    expect(bookings[2].bookingNumber, 2001);
  });

  test('getNextBookingNumber starts at 2001 and then counts up', () async {
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 2001);

    await CinemaDatabase.instance.insertBooking(
      buildBooking(2005, '1 x Interstellar', 9.50),
    );
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 2006);
  });

  test('opening the database file for the first time adds sample bookings',
      () async {
    await CinemaDatabase.instance.close();
    sqflite.databaseFactory = databaseFactoryFfiNoIsolate;
    final String folder = await sqflite.getDatabasesPath();
    final String filePath = join(folder, 'cinema_data.db');
    await sqflite.deleteDatabase(filePath);

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings.length, 3);
    expect(bookings[0].bookingNumber, 2003);
    expect(bookings[0].summary, '2 x Interstellar');
    expect(bookings[1].bookingNumber, 2002);
    expect(bookings[2].bookingNumber, 2001);
    expect(await CinemaDatabase.instance.getNextBookingNumber(), 2004);

    await CinemaDatabase.instance.close();
    await sqflite.deleteDatabase(filePath);
  });

  test('insertBooking saves the booking and its items together', () async {
    final int id = await CinemaDatabase.instance.insertBooking(
      const Booking(
        bookingNumber: 2001,
        summary: '2 x Interstellar, 1 x Jumanji: Welcome to the Jungle',
        total: 28.50,
        date: '01/12/2026 19:00',
        items: [interstellarItem, jumanjiItem],
      ),
    );

    final Database db = await CinemaDatabase.instance.database;
    final List<Map<String, Object?>> itemRows = await db.query(
      'booking_items',
      where: 'booking_id = ?',
      whereArgs: [id],
    );
    expect(itemRows.length, 2);

    final List<Booking> bookings =
        await CinemaDatabase.instance.getAllBookings();
    expect(bookings[0].items.length, 2);
    expect(bookings[0].items[0].movieTitle, 'Interstellar');
    expect(bookings[0].items[0].quantity, 2);
    expect(bookings[0].items[0].lineTotal, 19.00);
    expect(
      bookings[0].items[1].movieTitle,
      'Jumanji: Welcome to the Jungle',
    );
  });

  test('a failed item insert leaves no booking saved', () async {
    const BookingItem badItem = BookingItem(
      movieId: 'interstellar',
      movieTitle: 'Interstellar',
      unitPrice: 9.50,
      quantity: 0,
    );

    await expectLater(
      CinemaDatabase.instance.insertBooking(
        const Booking(
          bookingNumber: 2001,
          summary: '2 x Interstellar, 0 x Interstellar',
          total: 20.00,
          date: '01/12/2026 19:00',
          items: [interstellarItem, badItem],
        ),
      ),
      throwsA(isA<DatabaseException>()),
    );

    expect(await CinemaDatabase.instance.getAllBookings(), isEmpty);
    final Database db = await CinemaDatabase.instance.database;
    expect(await db.query('booking_items'), isEmpty);
  });

  test('an item cannot point at a booking that does not exist', () async {
    final Database db = await CinemaDatabase.instance.database;

    await expectLater(
      db.insert('booking_items', interstellarItem.toMap(999)),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('upgrading a version 1 database keeps its bookings and adds items',
      () async {
    await CinemaDatabase.instance.close();
    sqflite.databaseFactory = databaseFactoryFfiNoIsolate;
    final String folder = await sqflite.getDatabasesPath();
    final String filePath = join(folder, 'cinema_data.db');
    await sqflite.deleteDatabase(filePath);

    // Build a database the way version 1 of the app did.
    final Database oldDatabase = await databaseFactoryFfiNoIsolate
        .openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE bookings (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              booking_number INTEGER NOT NULL,
              summary TEXT NOT NULL,
              total REAL NOT NULL,
              date TEXT NOT NULL
            )
          ''');
          await db.insert('bookings', <String, Object?>{
            'booking_number': 1500,
            'summary': '1 x Interstellar',
            'total': 9.50,
            'date': '01/11/2026 18:00',
          });
        },
      ),
    );
    await oldDatabase.close();

    // Opening it with the current code runs the upgrade.
    final List<Booking> before = await CinemaDatabase.instance.getAllBookings();
    expect(before.length, 1);
    expect(before[0].bookingNumber, 1500);
    expect(before[0].summary, '1 x Interstellar');
    expect(before[0].items, isEmpty);

    final Database upgraded = await CinemaDatabase.instance.database;
    expect(await upgraded.getVersion(), 2);

    await CinemaDatabase.instance.insertBooking(
      const Booking(
        bookingNumber: 1501,
        summary: '2 x Interstellar',
        total: 20.00,
        date: '02/12/2026 10:30',
        items: [interstellarItem],
      ),
    );
    final List<Booking> after = await CinemaDatabase.instance.getAllBookings();
    expect(after.length, 2);
    expect(after[0].bookingNumber, 1501);
    expect(after[0].items.length, 1);
    expect(after[1].summary, '1 x Interstellar');

    await CinemaDatabase.instance.close();
    await sqflite.deleteDatabase(filePath);
  });
}
