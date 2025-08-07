import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Pour émulateur Android, utiliser 10.0.2.2
  // Pour émulateur iOS ou un appareil physique, utiliser l'IP de votre ordinateur sur le réseau
  final String _baseUrl = "http://192.168.246.4:5000/api";

  // --- Inscription ---
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    required String prenom,
    required int anneeNaissance,
    required String sexe,
    required double poids,
    required double taille,
  }) async {
    final url = Uri.parse('$_baseUrl/register');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        'email': email,
        'password': password,
        'name': name,
        'prenom': prenom,
        'annee_naissance': anneeNaissance,
        'sexe': sexe,
        'poids': poids,
        'taille': taille,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur lors de la création du compte: ${response.body}');
    }
  }

  // --- Connexion ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Erreur de connexion: ${response.body}');
    }
  }
}
