import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/basket_item.dart';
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

  String _formatPrice(double amount) {
    return '£${amount.toStringAsFixed(2)}';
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
                setState(() {
                  basket.clear();
                  _message = 'Thanks! Your tickets are booked.';
                });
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
