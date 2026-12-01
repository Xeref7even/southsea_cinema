import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/cinema_button.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  String _message = '';
  List<Booking> _pastBookings = [];
  bool _loadingBookings = true;
  String _bookingsError = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();
      if (!mounted) {
        return;
      }
      setState(() {
        _pastBookings = bookings;
        _bookingsError = '';
        _loadingBookings = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _bookingsError = 'Could not load past bookings.';
        _loadingBookings = false;
      });
    }
  }

  String _formatPrice(double amount) {
    return '£${amount.toStringAsFixed(2)}';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }

  String _formatDate(DateTime time) {
    final String day = _twoDigits(time.day);
    final String month = _twoDigits(time.month);
    final String hour = _twoDigits(time.hour);
    final String minute = _twoDigits(time.minute);
    return '$day/$month/${time.year} $hour:$minute';
  }

  String _buildSummary(List<BasketItem> items) {
    final List<String> parts = [];
    for (final BasketItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }
    return parts.join(', ');
  }

  Future<void> _checkout(BasketRepository basket) async {
    final String summary = _buildSummary(basket.getItems());
    final double total = basket.total;
    final String date = _formatDate(DateTime.now());

    try {
      final CinemaDatabase database = CinemaDatabase.instance;
      final int bookingNumber = await database.getNextBookingNumber();
      final Booking booking = Booking(
        bookingNumber: bookingNumber,
        summary: summary,
        total: total,
        date: date,
      );
      await database.insertBooking(booking);
      basket.clear();
      if (!mounted) {
        return;
      }
      setState(() {
        _message =
            'Booking #$bookingNumber confirmed! Your tickets are booked.';
      });
      await _loadBookings();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _message = 'Could not save your booking: $error';
      });
    }
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      color: cinemaSurface,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${booking.bookingNumber}',
                  style: const TextStyle(
                    color: cinemaFontWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _formatPrice(booking.total),
                  style: const TextStyle(color: cinemaFontWhite),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              booking.summary,
              style: const TextStyle(color: cinemaFontWhite),
            ),
            const SizedBox(height: 4),
            Text(
              booking.date,
              style: const TextStyle(color: cinemaFontMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPastBookings() {
    final List<Widget> widgets = [
      const SizedBox(height: 32),
      const Text(
        'Past Bookings',
        style: TextStyle(
          color: cinemaFontWhite,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 12),
    ];

    if (_loadingBookings) {
      widgets.add(
        const Text(
          'Loading past bookings...',
          style: TextStyle(color: cinemaFontMuted),
        ),
      );
    } else if (_bookingsError.isNotEmpty) {
      widgets.add(
        Text(
          _bookingsError,
          style: const TextStyle(color: cinemaFontMuted),
        ),
      );
    } else if (_pastBookings.isEmpty) {
      widgets.add(
        const Text(
          'No past bookings yet',
          style: TextStyle(color: cinemaFontMuted),
        ),
      );
    } else {
      for (final Booking booking in _pastBookings) {
        widgets.add(_buildBookingCard(booking));
      }
    }
    return widgets;
  }

  Widget _buildItemRow(BasketItem item, int index) {
    return Card(
      color: cinemaSurface,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.quantity} x ${item.movie.title}',
                    style: const TextStyle(
                      color: cinemaFontWhite,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.movie.screeningTime,
                    style: const TextStyle(color: cinemaFontMuted),
                  ),
                ],
              ),
            ),
            Text(
              _formatPrice(item.lineTotal),
              style: const TextStyle(color: cinemaFontWhite),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: cinemaBrand),
              tooltip: 'Remove',
              onPressed: () {
                setState(() {
                  BasketRepository.instance.removeItem(index);
                  _message = '';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BasketRepository basket = BasketRepository.instance;
    final List<BasketItem> items = basket.getItems();

    final List<Widget> children = [
      const Text(
        'My Basket',
        style: TextStyle(
          color: cinemaFontWhite,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (items.isEmpty) {
      children.add(
        const Text(
          'Your basket is empty',
          style: TextStyle(color: cinemaFontMuted),
        ),
      );
    } else {
      for (int index = 0; index < items.length; index++) {
        children.add(_buildItemRow(items[index], index));
      }
      children.add(const SizedBox(height: 16));
      children.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total (${basket.totalTickets} ticket(s))',
              style: cinemaHeaderStyle,
            ),
            Text(_formatPrice(basket.total), style: cinemaHeaderStyle),
          ],
        ),
      );
      children.add(const SizedBox(height: 16));
      children.add(
        Row(
          children: [
            CinemaButton(
              label: 'Checkout',
              onPressed: () {
                _checkout(basket);
              },
            ),
            const SizedBox(width: 12),
            CinemaButton(
              label: 'Clear Basket',
              onPressed: () {
                setState(() {
                  basket.clear();
                  _message = '';
                });
              },
            ),
          ],
        ),
      );
    }

    if (_message.isNotEmpty) {
      children.add(const SizedBox(height: 16));
      children.add(
        Text(
          _message,
          style: const TextStyle(
            color: cinemaBrand,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    children.addAll(_buildPastBookings());

    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}
