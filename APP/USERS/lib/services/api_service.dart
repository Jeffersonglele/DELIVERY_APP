import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/service.dart';

class UserApiService {
  static const String baseUrl = "http://10.0.0.2/FLUTTER";
  static const String apiKey = "123456789ABCDEF";

  // ------------------------
  // REGISTER USER
  // ------------------------
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String email,
    int? age,
    required String sexe,
    required String password,
    String? telephone,
    String? localisation,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php?endpoint=register");

      final body = {
        "nom": nom,
        "prenom": prenom,
        "email": email,
        if (age != null) "age": age,
        "sexe": sexe,
        "password": password,
        "role": "user",
        if (telephone != null) "telephone": telephone,
        if (localisation != null) "localisation": localisation,
      };

      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        return {
          "success": false,
          "message": "Erreur serveur: ${resp.statusCode}",
          "body": resp.body,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Erreur de connexion: $e"};
    }
  }

  // ------------------------
  // LOGIN USER
  // ------------------------
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php?endpoint=login");

      final body = jsonEncode({"email": email, "password": password});

      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
        body: body,
      );

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        return {
          "success": false,
          "message": "Erreur serveur: ${resp.statusCode}",
          "body": resp.body,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Erreur de connexion: $e"};
    }
  }
}

class ApiService {
  static const String baseUrl = "http://10.0.0.2/FLUTTER";
  static const String apiKey = "123456789ABCDEF";
  // Récupérer tous les services
  static Future<List<Service>> getServices() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api.php?endpoint=services'),
        headers: {'Content-Type': 'application/json', 'Jeff-API-KEY': apiKey},
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['success'] == true) {
          return (data['data'] as List)
              .map((service) => Service.fromJson(service))
              .toList();
        } else {
          throw Exception('Erreur: ${data['message']}');
        }
      } else {
        throw Exception(
          'Erreur de connexion au serveur: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}
