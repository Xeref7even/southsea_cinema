import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

const Movie testMovie1 = Movie(
  id: 'film-one',
  title: 'Film One',
  synopsis: 'Test synopsis',
  ageRating: '12A',
  screeningTime: 'Today, 19:00',
  ticketPrice: 9.50,
  imagePath: 'assets/images/interstellar.jpg',
);

const Movie testMovie2 = Movie(
  id: 'film-two',
  title: 'Film Two',
  synopsis: 'Test synopsis',
  ageRating: 'PG',
  screeningTime: 'Today, 17:00',
  ticketPrice: 8.00,
  imagePath: 'assets/images/jumanji.jpg',
);

void main() {
  setUp(() {
    BasketRepository.instance.clear();
  });

  group('BasketRepository tests', () {
    test('starts empty with zero totals', () {
      final BasketRepository basket = BasketRepository.instance;

      expect(basket.getItems(), isEmpty);
      expect(basket.isEmpty, isTrue);
      expect(basket.totalTickets, 0);
      expect(basket.total, 0.0);
    });

    test('adds items and calculates ticket count and total', () {
      final BasketRepository basket = BasketRepository.instance;

      basket.addItem(const BasketItem(movie: testMovie1, quantity: 2));
      basket.addItem(const BasketItem(movie: testMovie2, quantity: 1));

      expect(basket.getItems().length, 2);
      expect(basket.totalTickets, 3);
      expect(basket.total, 27.0);
    });

    test('removes an item by index', () {
      final BasketRepository basket = BasketRepository.instance;
      basket.addItem(const BasketItem(movie: testMovie1, quantity: 2));
      basket.addItem(const BasketItem(movie: testMovie2, quantity: 1));

      basket.removeItem(0);

      expect(basket.getItems().length, 1);
      expect(basket.getItems().first.movie.title, 'Film Two');
      expect(basket.total, 8.0);
    });

    test('ignores an index that does not exist', () {
      final BasketRepository basket = BasketRepository.instance;
      basket.addItem(const BasketItem(movie: testMovie1, quantity: 1));

      basket.removeItem(5);

      expect(basket.getItems().length, 1);
    });

    test('clear empties the basket', () {
      final BasketRepository basket = BasketRepository.instance;
      basket.addItem(const BasketItem(movie: testMovie1, quantity: 2));

      basket.clear();

      expect(basket.isEmpty, isTrue);
      expect(basket.total, 0.0);
    });

    test('BasketItem lineTotal is price times quantity', () {
      const BasketItem item = BasketItem(movie: testMovie1, quantity: 3);

      expect(item.lineTotal, 28.5);
    });
  });
}
