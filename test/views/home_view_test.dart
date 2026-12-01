import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

void useLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    rootBundle.clear();
  });

  group('Home page widget tests', () {
    testWidgets('shows the app title and welcome heading',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text('Southsea Cinema'), findsOneWidget);
      expect(find.text('Welcome to Southsea Cinema'), findsOneWidget);
    });

    testWidgets('shows a card for each movie', (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsNWidgets(3));
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('Jumanji: Welcome to the Jungle'), findsOneWidget);
      expect(find.text('Road to Ninja: Naruto the Movie'), findsOneWidget);
    });

    testWidgets('shows a booking button on every card',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(ElevatedButton, 'Book Tickets'),
        findsNWidgets(3),
      );
    });
  });

  group('Home page loading tests', () {
    testWidgets('shows a loading spinner until the films arrive',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(MovieCard), findsNothing);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(MovieCard), findsNWidgets(3));
    });

    testWidgets('shows an error message if the films cannot load',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeView(moviesAssetPath: 'assets/data/missing.json'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load films. Please try again later.'),
        findsOneWidget,
      );
      expect(find.byType(MovieCard), findsNothing);
    });
  });

  group('Booking flow widget tests', () {
    setUp(() {
      BasketRepository.instance.clear();
    });

    testWidgets('opens a film listing and adds tickets to the order',
        (WidgetTester tester) async {
      useLargeScreen(tester);
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Book Tickets').first,
      );
      await tester.pumpAndSettle();

      expect(find.byType(MovieListing), findsOneWidget);
      expect(find.text('Interstellar'), findsOneWidget);
      expect(find.text('Selected: 1 ticket(s)'), findsOneWidget);

      await tester.tap(find.text('Add To Order'));
      await tester.pump();

      expect(
        find.text('Added 1 ticket(s) for Interstellar to your order'),
        findsOneWidget,
      );
      expect(BasketRepository.instance.totalTickets, 1);
    });
  });
}
