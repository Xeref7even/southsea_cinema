import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/user_settings.dart';

void main() {
  group('UserSettings model tests', () {
    test('defaults to empty values and no newsletter', () {
      const UserSettings settings = UserSettings();

      expect(settings.name, isEmpty);
      expect(settings.email, isEmpty);
      expect(settings.receiveNewsletter, isFalse);
    });

    test('stores the values it is given', () {
      const UserSettings settings = UserSettings(
        name: 'Sam Lee',
        email: 'sam@example.com',
        receiveNewsletter: true,
      );

      expect(settings.name, 'Sam Lee');
      expect(settings.email, 'sam@example.com');
      expect(settings.receiveNewsletter, isTrue);
    });
  });
}
