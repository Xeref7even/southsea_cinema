import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

const Movie testMovie = Movie(
  id: 'film-one',
  title: 'Film One',
  synopsis: 'Test synopsis',
  ageRating: '12A',
  screeningTime: 'Today, 19:00',
  ticketPrice: 9.50,
  imagePath: 'assets/images/interstellar.jpg',
);

void useLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  group('MovieListing widget tests', () {
    testWidgets('shows the film details and the price per ticket',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(
        const MaterialApp(home: MovieListing(movie: testMovie)),
      );

      expect(find.text('Film One'), findsOneWidget);
      expect(find.text('Test synopsis'), findsOneWidget);
      expect(find.text('Today, 19:00 | £9.50 per ticket'), findsOneWidget);
      expect(find.text('Age rating: 12A'), findsOneWidget);
      expect(find.text('Selected: 1 ticket(s)'), findsOneWidget);
    });

    testWidgets('choosing 3 tickets adds 3 tickets to the basket',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(
        const MaterialApp(home: MovieListing(movie: testMovie)),
      );

      await tester.tap(find.byType(DropdownMenu<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, '3 Tickets').last);
      await tester.pumpAndSettle();

      expect(find.text('Selected: 3 ticket(s)'), findsOneWidget);

      await tester.tap(find.text('Add To Order'));
      await tester.pump();

      expect(
        find.text('Added 3 ticket(s) for Film One to your order'),
        findsOneWidget,
      );
      expect(BasketRepository.instance.totalTickets, 3);
      expect(BasketRepository.instance.total, 28.50);
    });
  });
}
