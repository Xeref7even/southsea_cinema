import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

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
}
