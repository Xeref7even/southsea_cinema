import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';

void main() {
  group('Movie model tests', () {
    test('creates Movie instance with given properties', () {
      const movie = Movie(
        id: 'test-film',
        title: 'Test Film',
        synopsis: 'A film used for testing.',
        ageRating: '15',
        screeningTime: 'Today, 20:00',
        ticketPrice: 7.25,
        imagePath: 'assets/images/interstellar.jpg',
      );

      expect(movie.id, 'test-film');
      expect(movie.title, 'Test Film');
      expect(movie.synopsis, 'A film used for testing.');
      expect(movie.ageRating, '15');
      expect(movie.screeningTime, 'Today, 20:00');
      expect(movie.ticketPrice, 7.25);
      expect(movie.imagePath, 'assets/images/interstellar.jpg');
    });

    test('formattedPrice shows a whole-pound price with two decimals', () {
      const movie = Movie(
        id: 'whole',
        title: 'Whole Pound Film',
        synopsis: 'Test synopsis',
        ageRating: 'PG',
        screeningTime: 'Today, 18:00',
        ticketPrice: 8,
        imagePath: 'assets/images/jumanji.jpg',
      );

      expect(movie.formattedPrice, '£8.00');
    });

    test('formattedPrice shows a price with pence', () {
      const movie = Movie(
        id: 'pence',
        title: 'Pence Film',
        synopsis: 'Test synopsis',
        ageRating: 'PG',
        screeningTime: 'Today, 18:00',
        ticketPrice: 9.5,
        imagePath: 'assets/images/naruto.jpg',
      );

      expect(movie.formattedPrice, '£9.50');
    });

    test('fromJson and toJson keep every field', () {
      final Map<String, dynamic> data = <String, dynamic>{
        'id': 'test-film',
        'title': 'Test Film',
        'synopsis': 'A film used for testing.',
        'ageRating': '15',
        'screeningTime': 'Today, 20:00',
        'ticketPrice': 7.25,
        'imagePath': 'assets/images/interstellar.jpg',
      };

      final Movie movie = Movie.fromJson(data);

      expect(movie.id, 'test-film');
      expect(movie.title, 'Test Film');
      expect(movie.synopsis, 'A film used for testing.');
      expect(movie.ageRating, '15');
      expect(movie.screeningTime, 'Today, 20:00');
      expect(movie.ticketPrice, 7.25);
      expect(movie.imagePath, 'assets/images/interstellar.jpg');
      expect(movie.toJson(), data);
    });

    test('fromJson accepts a whole-number price', () {
      final Map<String, dynamic> data = <String, dynamic>{
        'id': 'whole',
        'title': 'Whole Pound Film',
        'synopsis': 'Test synopsis',
        'ageRating': 'PG',
        'screeningTime': 'Today, 18:00',
        'ticketPrice': 8,
        'imagePath': 'assets/images/jumanji.jpg',
      };

      final Movie movie = Movie.fromJson(data);

      expect(movie.ticketPrice, 8.0);
      expect(movie.ticketPrice, isA<double>());
      expect(movie.formattedPrice, '£8.00');
    });
  });
}
