import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Movie testMovie = Movie(
  id: 'film-one',
  title: 'Film One',
  synopsis: 'Test synopsis',
  ageRating: '12A',
  screeningTime: 'Today, 19:00',
  ticketPrice: 9.50,
  imagePath: 'assets/images/interstellar.jpg',
);

// Runs an action with real database work, then redraws the screen.
Future<void> withDatabase(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  await tester.runAsync(() async {
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pump();
}

void main() {
  setUp(() async {
    BasketRepository.instance.clear();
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

  group('BasketView widget tests', () {
    testWidgets('shows an empty message when the basket is empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: BasketView()));

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);
    });

    testWidgets('shows basket items and the total',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketView()));

      expect(find.text('2 x Film One'), findsOneWidget);
      expect(find.text('Total (2 ticket(s))'), findsOneWidget);
      expect(find.text('£19.00'), findsNWidgets(2));
      expect(find.text('Service charge'), findsOneWidget);
      expect(find.text('£1.00'), findsOneWidget);
      expect(find.text('Total to pay'), findsOneWidget);
      expect(find.text('£20.00'), findsOneWidget);
      expect(find.text('Checkout'), findsOneWidget);
    });

    testWidgets('removes an item when delete is tapped',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(BasketRepository.instance.isEmpty, isTrue);
    });

    testWidgets('checkout saves a numbered booking and empties the basket',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await withDatabase(tester, () async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
      });
      await withDatabase(tester, () async {
        await tester.tap(find.text('Checkout'));
      });

      expect(
        find.text('Booking #2001 confirmed! Your tickets are booked.'),
        findsOneWidget,
      );
      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(BasketRepository.instance.isEmpty, isTrue);

      final List<Booking>? saved = await tester.runAsync(() async {
        return CinemaDatabase.instance.getAllBookings();
      });
      expect(saved, isNotNull);
      expect(saved!.length, 1);
      expect(saved[0].bookingNumber, 2001);
      expect(saved[0].summary, '2 x Film One');
      expect(saved[0].total, 20.00);
      expect(saved[0].items.length, 1);
      expect(saved[0].items[0].movieTitle, 'Film One');
      expect(saved[0].items[0].unitPrice, 9.50);
      expect(saved[0].items[0].quantity, 2);

      expect(find.text('Booking #2001'), findsOneWidget);
      expect(find.text('2 x Film One'), findsOneWidget);
      expect(find.text('£9.50 each = £19.00'), findsOneWidget);
      expect(find.text('Service charge'), findsOneWidget);
      expect(find.text('£20.00'), findsOneWidget);
    });

    testWidgets('shows a message when there are no past bookings',
        (WidgetTester tester) async {
      await withDatabase(tester, () async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
      });

      expect(find.text('Past Bookings'), findsOneWidget);
      expect(find.text('No past bookings yet'), findsOneWidget);
    });

    testWidgets('lists past bookings newest first',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 2001,
            summary: '1 x Film One',
            total: 9.50,
            date: '01/12/2026 18:00',
          ),
        );
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 2002,
            summary: '3 x Film One',
            total: 28.50,
            date: '01/12/2026 19:00',
          ),
        );
      });

      await withDatabase(tester, () async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
      });

      expect(find.text('No past bookings yet'), findsNothing);
      final double newest = tester.getTopLeft(find.text('Booking #2002')).dy;
      final double oldest = tester.getTopLeft(find.text('Booking #2001')).dy;
      expect(newest, lessThan(oldest));
      expect(find.text('£28.50'), findsOneWidget);
    });

    testWidgets('keeps the basket when the booking cannot be saved',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );
      await tester.runAsync(() async {
        final Database database = await CinemaDatabase.instance.database;
        await database.execute('DROP TABLE bookings');
      });

      await withDatabase(tester, () async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
      });
      await withDatabase(tester, () async {
        await tester.tap(find.text('Checkout'));
      });

      expect(
        find.textContaining('Could not save your booking'),
        findsOneWidget,
      );
      expect(find.text('1 x Film One'), findsOneWidget);
      expect(BasketRepository.instance.totalTickets, 1);
    });

    testWidgets('clear basket empties the basket without saving a booking',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );
      await withDatabase(tester, () async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
      });

      await tester.tap(find.text('Clear Basket'));
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('2 x Film One'), findsNothing);
      expect(BasketRepository.instance.isEmpty, isTrue);

      final List<Booking>? saved = await tester.runAsync<List<Booking>>(
        () async {
          return CinemaDatabase.instance.getAllBookings();
        },
      );
      expect(saved, isEmpty);
    });
  });
}
