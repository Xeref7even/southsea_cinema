import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void useLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> bookFilm(WidgetTester tester, int cardIndex) async {
  await tester.tap(
    find.widgetWithText(ElevatedButton, 'Book Tickets').at(cardIndex),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Add To Order'));
  await tester.pump();
}

Future<void> goBack(WidgetTester tester) async {
  final NavigatorState navigator = tester.state(find.byType(Navigator));
  navigator.pop();
  await tester.pumpAndSettle();
}

Future<void> openBasket(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.text('My Basket'));
  await tester.pumpAndSettle();
}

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
    rootBundle.clear();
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

  group('Booking flow with JSON-loaded films', () {
    testWidgets('books two films, shows them in the basket and removes one',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await bookFilm(tester, 0);
      await goBack(tester);
      await bookFilm(tester, 1);
      await openBasket(tester);

      expect(find.byType(BasketView), findsOneWidget);
      expect(find.text('1 x Interstellar'), findsOneWidget);
      expect(find.text('1 x Jumanji: Welcome to the Jungle'), findsOneWidget);
      expect(find.text('Total (2 ticket(s))'), findsOneWidget);
      expect(find.text('£18.00'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pump();

      expect(find.text('1 x Interstellar'), findsNothing);
      expect(find.text('Total (1 ticket(s))'), findsOneWidget);
      expect(BasketRepository.instance.totalTickets, 1);
    });

    testWidgets('checkout saves the booking and shows its number',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await bookFilm(tester, 2);
      await openBasket(tester);

      expect(find.text('1 x Road to Ninja: Naruto the Movie'), findsOneWidget);

      await withDatabase(tester, () async {});
      await withDatabase(tester, () async {
        await tester.tap(find.text('Checkout'));
      });

      expect(
        find.text('Booking #2001 confirmed! Your tickets are booked.'),
        findsOneWidget,
      );
      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('Booking #2001'), findsOneWidget);
      expect(find.text('1 x Road to Ninja: Naruto the Movie'), findsOneWidget);
      expect(BasketRepository.instance.isEmpty, isTrue);
    });
  });
}
