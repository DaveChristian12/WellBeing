import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  final String _apiKey =
      'AIzaSyB8Wsuzq9lDNB6VJgKuSEcryqTZ42j7ngo'; // Remplace par ta vraie clé
  final String _url =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent?key=AIzaSyB8Wsuzq9lDNB6VJgKuSEcryqTZ42j7ngo';

  Future<String> generateMenu(String prompt) async {
    final uri = Uri.parse('$_url$_apiKey');

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "contents": [
          {
            "parts": [
              {"text": prompt},
            ],
          },
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final candidates = data['candidates'];
      if (candidates != null && candidates.isNotEmpty) {
        return candidates[0]['content']['parts'][0]['text'];
      } else {
        throw Exception('Réponse vide de Gemini.');
      }
    } else {
      throw Exception('Erreur Gemini: ${response.body}');
    }
  }
}
