import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/user_settings.dart';
import 'package:southsea_cinema/widgets/cinema_button.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class SettingsView extends StatefulWidget {
  final bool lightMode;
  final ValueChanged<bool>? onLightModeChanged;

  const SettingsView({
    super.key,
    this.lightMode = false,
    this.onLightModeChanged,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  bool _receiveNewsletter = false;
  bool _lightMode = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _lightMode = widget.lightMode;
    _nameController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final UserSettings settings = UserSettings(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      receiveNewsletter: _receiveNewsletter,
    );

    setState(() {
      if (settings.name.isEmpty) {
        _message = 'Please enter your name';
      } else {
        _message = 'Settings saved for ${settings.name}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text(appTitle),
      ),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'My Settings',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Full name',
                hintText: 'Enter your name',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Email address',
                hintText: 'Enter your email',
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              key: const Key('lightModeSwitch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Light mode'),
              subtitle: const Text('Use a light background instead of dark'),
              value: _lightMode,
              onChanged: (bool value) {
                setState(() {
                  _lightMode = value;
                });
                final ValueChanged<bool>? onChanged = widget.onLightModeChanged;
                if (onChanged != null) {
                  onChanged(value);
                }
              },
            ),
            Row(
              children: [
                const Expanded(
                  child: Text('Receive film news and offers'),
                ),
                Switch(
                  key: const Key('newsletterSwitch'),
                  value: _receiveNewsletter,
                  onChanged: (bool value) {
                    setState(() {
                      _receiveNewsletter = value;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            CinemaButton(label: 'Save Settings', onPressed: _saveSettings),
            const SizedBox(height: 12),
            Text(
              _message,
              style: const TextStyle(
                color: cinemaBrand,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
