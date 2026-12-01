import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

ThemeMode currentThemeMode(WidgetTester tester) {
  final MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  return app.themeMode ?? ThemeMode.system;
}

Future<bool?> savedLightMode(WidgetTester tester) async {
  return tester.runAsync<bool?>(() async {
    return SharedPreferencesAsync().getBool(prefLightMode);
  });
}

void main() {
  test('Android is supported', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(isSupportedPlatform(), isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Other platforms are not supported', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(isSupportedPlatform(), isFalse);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('The unsupported platform screen explains what to do',
      (WidgetTester tester) async {
    await tester.pumpWidget(const UnsupportedPlatformApp());

    expect(find.textContaining('Android emulator'), findsOneWidget);
  });

  group('Light and dark mode', () {
    setUp(() {
      rootBundle.clear();
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    testWidgets('starts in dark mode when nothing is saved',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(currentThemeMode(tester), ThemeMode.dark);
      final ThemeData theme = Theme.of(tester.element(find.byType(HomeView)));
      expect(theme.brightness, Brightness.dark);
    });

    testWidgets('opens in light mode when light mode was saved',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await SharedPreferencesAsync().setBool(prefLightMode, true);
      });

      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(currentThemeMode(tester), ThemeMode.light);
      final ThemeData theme = Theme.of(tester.element(find.byType(HomeView)));
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, cinemaLightBackground);
    });

    testWidgets('the settings switch changes and saves the mode',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);

      final Finder lightSwitch = find.byKey(const Key('lightModeSwitch'));
      await tester.tap(lightSwitch);
      await tester.pumpAndSettle();

      expect(currentThemeMode(tester), ThemeMode.light);
      expect(await savedLightMode(tester), isTrue);

      await tester.tap(lightSwitch);
      await tester.pumpAndSettle();

      expect(currentThemeMode(tester), ThemeMode.dark);
      expect(await savedLightMode(tester), isFalse);
    });
  });

  group('buildApp', () {
    test('builds the cinema app on Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        expect(buildApp(), isA<SouthseaCinemaApp>());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    test('builds the unsupported screen on other platforms', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(buildApp(), isA<UnsupportedPlatformApp>());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
