import 'dart:convert';
import 'package:http/http.dart' as http;

class DeliveryApiService {
  static const String baseUrl = "http://127.0.0.1/FLUTTER";
  static const String apiKey = "123456789ABCDEF";

  // ------------------------
  // REGISTER DELIVERY
  // ------------------------
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String email,
    int? age,
    required String sexe,
    required String password,
    String vehiculeType = "moto",
    String? zone,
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
        "vehicule_type": vehiculeType,
        "zone": zone,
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
          "message": "Erreur serveur : ${resp.statusCode}",
          "body": resp.body,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Erreur de connexion : $e"};
    }
  }

  // ------------------------
  // LOGIN DELIVERY
  // ------------------------
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php?endpoint=login");

      final body = jsonEncode({"email": email, "password": password});

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
        body: body,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Erreur serveur : ${response.statusCode}",
          "body": response.body,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Erreur de connexion : $e"};
    }
  }

  // ------------------------
  // GET DELIVERY PROFILE (optionnel)
  // ------------------------
  static Future<Map<String, dynamic>> getProfile(int userId) async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php?endpoint=delivery_profile&user_id=$userId",
      );
      final resp = await http.get(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
      );

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body);
      } else {
        return {
          "success": false,
          "message": "Erreur serveur: ${resp.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "Erreur de connexion: $e"};
    }
  }
}
