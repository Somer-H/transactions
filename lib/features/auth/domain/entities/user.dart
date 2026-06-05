class User {
  final int? id;
  final String username;
  final String name;
  final String lastName;
  final String? token;

  User({
    this.id,
    required this.username,
    required this.name,
    required this.lastName,
    this.token,
  });
}
