import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/cinema_button.dart';

void main() {
  group('CinemaButton widget tests', () {
    testWidgets('shows its label', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CinemaButton(label: 'Book Tickets', onPressed: () {}),
          ),
        ),
      );

      expect(find.text('Book Tickets'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CinemaButton(
              label: 'Book Tickets',
              onPressed: () {
                wasPressed = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Book Tickets'));
      await tester.pump();

      expect(wasPressed, isTrue);
    });

    testWidgets('has square corners', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CinemaButton(label: 'Book Tickets', onPressed: () {}),
          ),
        ),
      );

      final ElevatedButton button =
          tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      final OutlinedBorder? shape = button.style?.shape?.resolve({});

      expect(
        shape,
        const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      );
    });
  });
}
