import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  group('SettingsView widget tests', () {
    testWidgets('shows the form fields, two switches and save button',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));

      expect(find.text('My Settings'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byKey(const Key('newsletterSwitch')), findsOneWidget);
      expect(find.byKey(const Key('lightModeSwitch')), findsOneWidget);
      expect(find.text('Light mode'), findsOneWidget);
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

      final Finder newsletter = find.byKey(const Key('newsletterSwitch'));
      expect(tester.widget<Switch>(newsletter).value, isFalse);
      await tester.tap(newsletter);
      await tester.pump();
      expect(tester.widget<Switch>(newsletter).value, isTrue);

      await tester.tap(find.text('Save Settings'));
      await tester.pump();

      expect(find.text('Settings saved for Sam Lee'), findsOneWidget);
    });

    testWidgets('light mode switch starts from the current mode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SettingsView(lightMode: true)),
      );

      final Finder lightSwitch = find.byKey(const Key('lightModeSwitch'));
      expect(tester.widget<SwitchListTile>(lightSwitch).value, isTrue);
    });

    testWidgets('turning on light mode tells the app straight away',
        (WidgetTester tester) async {
      bool? changedTo;
      await tester.pumpWidget(
        MaterialApp(
          home: SettingsView(
            onLightModeChanged: (bool value) {
              changedTo = value;
            },
          ),
        ),
      );

      final Finder lightSwitch = find.byKey(const Key('lightModeSwitch'));
      expect(tester.widget<SwitchListTile>(lightSwitch).value, isFalse);

      await tester.tap(lightSwitch);
      await tester.pump();

      expect(changedTo, isTrue);
      expect(tester.widget<SwitchListTile>(lightSwitch).value, isTrue);
    });
  });
}
