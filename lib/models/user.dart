// lib/models/user.dart
class User {
  final int id;
  final String email;
  final String name;
  final String prenom;
  // ... ajoutez les autres champs

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.prenom,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user_id'] ?? json['id'], // L'API renvoie parfois 'user_id'
      email: json['email'],
      name: json['name'],
      prenom: json['renom'],
    );
  }
}
