import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/theme.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Bookings are saved with SQLite (sqflite), which is set up for Android.
bool isSupportedPlatform() {
  if (kIsWeb) {
    return false;
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return true;
  }
  return false;
}

// Picks the real app on Android and the message screen everywhere else.
Widget buildApp() {
  if (isSupportedPlatform()) {
    return const SouthseaCinemaApp();
  }
  return const UnsupportedPlatformApp();
}

void main() {
  runApp(buildApp());
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'Southsea Cinema saves bookings with SQLite and is set up to '
              'run on Android only. Stop the app and run it on an Android '
              'emulator or device instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({super.key});

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  bool _lightMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      final bool? savedLightMode = await prefs.getBool(prefLightMode);
      if (!mounted) {
        return;
      }
      setState(() {
        _lightMode = savedLightMode ?? false;
      });
    } catch (error) {
      // If the saved choice cannot be read, the app stays in dark mode.
    }
  }

  Future<void> _setLightMode(bool lightMode) async {
    setState(() {
      _lightMode = lightMode;
    });
    try {
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      await prefs.setBool(prefLightMode, lightMode);
    } catch (error) {
      // The new mode still applies now, it just will not be remembered.
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeMode themeMode = ThemeMode.dark;
    if (_lightMode) {
      themeMode = ThemeMode.light;
    }
    return MaterialApp(
      title: 'Southsea Cinema & Arts Centre',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: themeMode,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => const BasketView(),
        '/settings': (context) => SettingsView(
              lightMode: _lightMode,
              onLightModeChanged: _setLightMode,
            ),
      },
    );
  }
}
