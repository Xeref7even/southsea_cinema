class UserSettings {
  final String name;
  final String email;
  final bool receiveNewsletter;

  const UserSettings({
    this.name = '',
    this.email = '',
    this.receiveNewsletter = false,
  });
}
