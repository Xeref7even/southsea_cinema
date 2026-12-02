import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  const BookingItem item = BookingItem(
    movieId: 'jumanji',
    movieTitle: 'Jumanji: Welcome to the Jungle',
    unitPrice: 8.50,
    quantity: 3,
  );

  test('lineTotal is the unit price times the quantity', () {
    expect(item.lineTotal, 25.50);
  });

  test('toMap links the item to its booking and leaves out a new id', () {
    expect(item.toMap(7), <String, Object?>{
      'booking_id': 7,
      'movie_id': 'jumanji',
      'movie_title': 'Jumanji: Welcome to the Jungle',
      'unit_price': 8.50,
      'quantity': 3,
    });
  });

  test('A database row converts back into an item', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 4,
      'booking_id': 7,
      'movie_id': 'interstellar',
      'movie_title': 'Interstellar',
      'unit_price': 9.50,
      'quantity': 1,
    };
    final BookingItem restored = BookingItem.fromMap(row);
    expect(restored.id, 4);
    expect(restored.bookingId, 7);
    expect(restored.movieId, 'interstellar');
    expect(restored.movieTitle, 'Interstellar');
    expect(restored.unitPrice, 9.50);
    expect(restored.quantity, 1);
    expect(restored.toMap(7), row);
  });

  test('A whole-number price from SQLite becomes a double', () {
    final Map<String, Object?> row = item.toMap(7);
    row['unit_price'] = 8;
    final BookingItem restored = BookingItem.fromMap(row);
    expect(restored.unitPrice, 8.0);
    expect(restored.unitPrice, isA<double>());
  });
}
