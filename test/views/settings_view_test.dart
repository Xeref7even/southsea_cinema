import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  group('SettingsView widget tests', () {
    testWidgets('shows the form fields, switch and save button',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));

      expect(find.text('My Settings'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(Switch), findsOneWidget);
      expect(find.text('Save Settings'), findsOneWidget);
    });

    testWidgets('asks for a name if it is left empty',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));

      await tester.tap(find.text('Save Settings'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);
    });

    testWidgets('saves entered details and toggles the switch',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));

      await tester.enterText(
        find.widgetWithText(TextField, 'Full name'),
        'Sam Lee',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Email address'),
        'sam@example.com',
      );

      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tester.tap(find.text('Save Settings'));
      await tester.pump();

      expect(find.text('Settings saved for Sam Lee'), findsOneWidget);
    });
  });
}
