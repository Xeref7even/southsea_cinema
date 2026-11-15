import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MovieRepository unit tests', () {
    test('getMovies returns three movies', () {
      final MovieRepository repository = MovieRepository();
      final List<Movie> movies = repository.getMovies();

      expect(movies.length, 3);
    });

    test('getMovieById returns matching movie when id exists', () {
      final MovieRepository repository = MovieRepository();
      final Movie? movie = repository.getMovieById('interstellar');

      expect(movie, isNotNull);
      expect(movie?.title, 'Interstellar');
      expect(movie?.ticketPrice, 9.50);
    });

    test('getMovieById returns null when id does not exist', () {
      final MovieRepository repository = MovieRepository();
      final Movie? movie = repository.getMovieById('not-a-real-film');

      expect(movie, isNull);
    });

    test('loadMoviesFromAsset reads every film from the JSON file', () async {
      final MovieRepository repository = MovieRepository();
      final List<Movie> movies = await repository.loadMoviesFromAsset();

      expect(movies.length, 3);
      expect(movies[0].id, 'interstellar');
      expect(movies[0].ticketPrice, 9.50);
      expect(movies[1].id, 'jumanji');
      expect(movies[1].title, 'Jumanji: Welcome to the Jungle');
      expect(movies[2].id, 'road-to-ninja');
      expect(movies[2].ticketPrice, 8.0);
      expect(movies[2].imagePath, 'assets/images/naruto.jpg');
      expect(repository.getMovies(), movies);
    });
  });
}
