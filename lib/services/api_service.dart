import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String _baseUrl = "https://app-web-wellbeing-3.onrender.com/api";

  // --- INSCRIPTION ---
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    required String renom,
    int? anneeNaissance,
    String? sexe,
    double? poids,
    double? taille,
  }) async {
    final url = Uri.parse('$_baseUrl/register');
    final Map<String, dynamic> body = {
      'email': email,
      'password': password,
      'name': name,
      'renom': renom,
    };
    if (anneeNaissance != null) body['annee_naissance'] = anneeNaissance;
    if (sexe != null) body['sexe'] = sexe;
    if (poids != null) body['poids'] = poids;
    if (taille != null) body['taille'] = taille;

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(body),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur lors de l’inscription');
    }
  }

  // --- CONNEXION ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({'email': email, 'password': password}),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur de connexion');
    }
  }

  // --- RÉCUPÉRER PROFIL ---
  Future<Map<String, dynamic>> getUser(int id) async {
    final url = Uri.parse('$_baseUrl/user/$id');
    final response = await http.get(url);

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur récupération profil');
    }
  }

  // --- MODIFIER PROFIL ---
  Future<Map<String, dynamic>> updateUser(
    int id,
    Map<String, dynamic> updates,
  ) async {
    final url = Uri.parse('$_baseUrl/user/$id');
    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(updates),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur mise à jour profil');
    }
  }

  // --- SUPPRIMER PROFIL ---
  Future<Map<String, dynamic>> deleteUser(int id) async {
    final url = Uri.parse('$_baseUrl/user/$id');
    final response = await http.delete(url);

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur suppression profil');
    }
  }

  // --- CALCUL IMC ---
  Future<Map<String, dynamic>> calculImc(double poids, double taille) async {
    final url = Uri.parse('$_baseUrl/imc');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({'poids': poids, 'taille': taille}),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur calcul IMC');
    }
  }

  // --- GÉNÉRER MENU ---
  Future<Map<String, dynamic>> genererMenu({
    required int nombrePersonnes,
    required String typeRecette,
  }) async {
    final url = Uri.parse('$_baseUrl/menu');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        'nombre_personnes': nombrePersonnes,
        'type_recette': typeRecette,
      }),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur génération menu');
    }
  }

  // --- GÉNÉRER RECETTES ---
  Future<Map<String, dynamic>> generateRecettes(List<String> plats) async {
    final url = Uri.parse('$_baseUrl/recettes');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode({'plats': plats}),
    );

    final data = json.decode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Erreur génération recettes');
    }
  }
}
