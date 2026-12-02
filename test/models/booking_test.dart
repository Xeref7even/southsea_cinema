import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';

void main() {
  const Booking booking = Booking(
    bookingNumber: 2004,
    summary: '2 x Interstellar',
    total: 19.00,
    date: '01/12/2026 19:00',
  );

  test('New bookings leave out the database id and convert to a map', () {
    expect(booking.id, isNull);
    expect(booking.toMap(), <String, Object?>{
      'booking_number': 2004,
      'summary': '2 x Interstellar',
      'total': 19.00,
      'date': '01/12/2026 19:00',
    });
  });

  test('A database row converts back into a booking', () {
    final Map<String, Object?> row = <String, Object?>{
      'id': 5,
      'booking_number': 2010,
      'summary': '1 x Road to Ninja: Naruto the Movie',
      'total': 8.0,
      'date': '02/12/2026 18:00',
    };
    final Booking restored = Booking.fromMap(row);
    expect(restored.id, 5);
    expect(restored.bookingNumber, 2010);
    expect(restored.summary, '1 x Road to Ninja: Naruto the Movie');
    expect(restored.total, 8.0);
    expect(restored.date, '02/12/2026 18:00');
    expect(restored.toMap(), row);
  });

  test('Whole-number totals from SQLite become doubles', () {
    final Map<String, Object?> row = booking.toMap();
    row['total'] = 8;
    final Booking restored = Booking.fromMap(row);
    expect(restored.total, 8.0);
    expect(restored.total, isA<double>());
  });

  test('A booking keeps the items it is given and starts with none', () {
    expect(booking.items, isEmpty);

    const BookingItem item = BookingItem(
      movieId: 'interstellar',
      movieTitle: 'Interstellar',
      unitPrice: 9.50,
      quantity: 2,
    );
    final Booking restored = Booking.fromMap(
      booking.toMap(),
      items: const [item],
    );
    expect(restored.items.length, 1);
    expect(restored.items[0].movieTitle, 'Interstellar');
    expect(restored.toMap().containsKey('items'), isFalse);
  });
}
