import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

const Movie testMovie = Movie(
  id: 'film-one',
  title: 'Film One',
  synopsis: 'Test synopsis',
  ageRating: '12A',
  screeningTime: 'Today, 19:00',
  ticketPrice: 9.50,
  imagePath: 'assets/images/interstellar.jpg',
);

void main() {
  setUp(() {
    BasketRepository.instance.clear();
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

    testWidgets('checkout empties the basket and shows a message',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );

      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.tap(find.text('Checkout'));
      await tester.pump();

      expect(find.text('Thanks! Your tickets are booked.'), findsOneWidget);
      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(BasketRepository.instance.isEmpty, isTrue);
    });
  });
}
