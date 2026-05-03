import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:universal_html/html.dart' as html;
import 'package:flutter/material.dart' show TimeOfDay;

class ProviderApiService {
  static const String baseUrl = "http://127.0.0.1/FLUTTER";
  static const String apiKey = "123456789ABCDEF";
  static const String _tokenKey = "auth_token";
  static const String _userIdKey = "user_id";

  static String? _token;
  static int? _userId;

  // ========================
  // INITIALISATION DU TOKEN (LocalStorage Web)
  // ========================
  static Future<void> initToken() async {
    try {
      _token = html.window.localStorage[_tokenKey];
      final userIdStr = html.window.localStorage[_userIdKey];

      if (userIdStr != null) {
        _userId = int.tryParse(userIdStr);
      }

      if (_token != null) {
        print("Token récupéré: ${_token!.substring(0, 20)}...");
        print(" User ID: $_userId");
      } else {
        print(" Aucun token trouvé");
      }
    } catch (e) {
      print(" Erreur initToken: $e");
    }
  }

  // ========================
  // SAUVEGARDER LE TOKEN (LocalStorage Web)
  // ========================
  static Future<void> setToken(String token, int userId) async {
    try {
      _token = token;
      _userId = userId;

      html.window.localStorage[_tokenKey] = token;
      html.window.localStorage[_userIdKey] = userId.toString();

      print("Token sauvegardé: ${token.substring(0, 20)}...");
      print(" User ID sauvegardé: $userId");
    } catch (e) {
      print(" Erreur setToken: $e");
    }
  }

  // ========================
  // SUPPRIMER LE TOKEN (LOGOUT)
  // ========================
  static Future<void> clearToken() async {
    try {
      _token = null;
      _userId = null;

      html.window.localStorage.remove(_tokenKey);
      html.window.localStorage.remove(_userIdKey);

      print(" Token supprimé");
    } catch (e) {
      print(" Erreur clearToken: $e");
    }
  }

  // ========================
  // VÉRIFIER SI CONNECTÉ
  // ========================
  static bool get isAuthenticated => _token != null;
  static int? get currentUserId => _userId;

  // ========================
  // HEADERS AVEC TOKEN
  // ========================
  static Map<String, String> get _headers {
    final headers = {
      "Content-Type": "application/json",
      "Jeff-API-KEY": apiKey,
    };

    if (_token != null) {
      headers["Authorization"] = "Bearer $_token";
      print(" Header Authorization: Bearer ${_token!.substring(0, 20)}...");
    } else {
      print("Aucun token disponible pour les headers");
    }

    return headers;
  }

  // ========================
  // REGISTER PROVIDER
  // ========================
  static Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String entreprise,
    required String email,
    required String password,
    required String telephone,
    required String localisation,
    required String sexe,
    required String description,
  }) async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'register'});

      final body = {
        "nom": nom,
        "prenom": prenom,
        "entreprise": entreprise,
        "email": email,
        "telephone": telephone,
        "localisation": localisation,
        "description": description,
        "password": password,
        "sexe": sexe,
        "role": "provider",
      };

      print(" Requête REGISTER: $uri");

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
        body: jsonEncode(body),
      );

      print(" Réponse REGISTER: ${response.statusCode}");
      print(" Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Si le register renvoie aussi un token
        if (data["success"] == true &&
            data["token"] != null &&
            data["user"]?["id"] != null) {
          await setToken(data["token"], data["user"]["id"]);
        }

        return data;
      } else {
        return {
          "success": false,
          "message": "Erreur serveur : ${response.statusCode}",
          "body": response.body,
        };
      }
    } catch (e) {
      print(" Erreur register: $e");
      return {"success": false, "message": "Erreur de connexion : $e"};
    }
  }

  // ========================
  // LOGIN PROVIDER
  // ========================
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'login'});

      print(" Requête LOGIN: $uri");

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json", "Jeff-API-KEY": apiKey},
        body: jsonEncode({
          "email": email,
          "password": password,
          "role": "provider",
        }),
      );

      print(" Réponse LOGIN: ${response.statusCode}");
      print(" Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (data["success"] == true && data["token"] != null) {
        final userId = data["user"]?["id"];

        if (userId != null) {
          await setToken(data["token"], userId);
          print(" Login réussi - User ID: $userId");
          print(
            " Token stocké: ${data["token"].toString().substring(0, 30)}...",
          );
        } else {
          print(" Token reçu mais pas d'ID utilisateur");
        }
      }

      return data;
    } catch (e) {
      print("Erreur login: $e");
      return {"success": false, "message": "Erreur de connexion : $e"};
    }
  }

  // ========================
  // LOGOUT
  // ========================
  static Future<void> logout() async {
    await clearToken();
  }

  /// Récupère tous les services d'un fournisseur spécifique
  /// [providerId] : L'identifiant du fournisseur
  /// Retourne une liste des services ou une erreur
  static Future<Map<String, dynamic>> getMyServices(int providerId) async {
    if (providerId <= 0) {
      return {'success': false, 'message': 'ID de fournisseur invalide'};
    }

    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {
          'endpoint': 'services',
          'provider_id': providerId.toString(),
        },
      );

      print('🔄 Récupération des services pour le fournisseur $providerId...');
      print('📡 URL: $uri');

      final response = await http
          .get(uri, headers: _headers)
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () =>
                throw TimeoutException('La requête a pris trop de temps'),
          );

      print('Réponse reçue - Statut: ${response.statusCode}');

      if (response.statusCode == 401) {
        final errorMsg = 'Session expirée, veuillez vous reconnecter';
        print(' $errorMsg');
        return {'success': false, 'message': errorMsg, 'shouldLogout': true};
      }

      if (response.statusCode != 200) {
        throw Exception('Erreur HTTP ${response.statusCode}');
      }

      if (response.body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        final services = responseData['data'] ?? [];
        print(' ${services.length} services récupérés avec succès');
      } else {
        print(' Aucun service trouvé ou erreur: ${responseData['message']}');
      }

      return responseData;
    } on TimeoutException catch (e) {
      print(' Erreur de délai: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion.',
      };
    } on FormatException catch (e) {
      print(' Erreur de format: $e');
      return {
        'success': false,
        'message': 'Erreur de traitement des données reçues.',
      };
    } on http.ClientException catch (e) {
      print(' Erreur de connexion: $e');
      return {
        'success': false,
        'message':
            'Impossible de se connecter au serveur. Vérifiez votre connexion internet.',
      };
    } catch (e) {
      print(' Erreur inattendue dans getMyServices: $e');
      return {
        'success': false,
        'message':
            'Une erreur est survenue lors de la récupération des services.',
      };
    }
  }

  // ========================
  // CREATE SERVICE
  // ========================
  /// Crée un nouveau service pour un fournisseur
  /// Retourne une Map contenant la réponse du serveur
  /// En cas d'erreur, retourne une Map avec success: false et un message d'erreur
  static Future<Map<String, dynamic>> createService({
    required int providerId,
    required String nom,
    String? description,
    double? prix,
    String? categorie,
  }) async {
    try {
      // Validation des entrées
      if (providerId <= 0) {
        throw ArgumentError('ID de fournisseur invalide');
      }
      if (nom.trim().isEmpty) {
        throw ArgumentError('Le nom du service est requis');
      }
      if (prix != null && prix < 0) {
        throw ArgumentError('Le prix ne peut pas être négatif');
      }

      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'services'});

      print('Envoi de la requête de création de service...');
      print('URL: $uri');
      print(
        ' Données: {nom: $nom, description: $description, prix: $prix, categorie: $categorie}',
      );

      final response = await http
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({
              "provider_id": providerId,
              "nom": nom.trim(),
              if (description != null && description.isNotEmpty)
                "description": description.trim(),
              if (prix != null) "prix": prix,
              if (categorie != null && categorie.isNotEmpty)
                "categorie": categorie.trim(),
            }),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException('La requête a expiré après 30 secondes');
            },
          );

      print(' Réponse reçue - Statut: ${response.statusCode}');

      // Vérification de la réponse vide
      if (response.body.isEmpty) {
        throw Exception('Réserve vide reçue du serveur');
      }

      final responseData = jsonDecode(response.body);

      // Journalisation conditionnelle basée sur le succès
      if (responseData['success'] == true) {
        print(
          ' Service créé avec succès! ID: ${responseData['data']?['id'] ?? 'N/A'}',
        );
      } else {
        print(
          ' Échec de la création du service: ${responseData['message'] ?? 'Raison inconnue'}',
        );
      }

      return responseData;
    } on TimeoutException catch (e) {
      print(' Erreur de délai d\'attente: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion internet.',
      };
    } on FormatException catch (e) {
      print(' Erreur de format dans la réponse: $e');
      return {
        'success': false,
        'message': 'Erreur de format dans la réponse du serveur.',
      };
    } on http.ClientException catch (e) {
      print(' Erreur de connexion: $e');
      return {
        'success': false,
        'message':
            'Impossible de se connecter au serveur. Veuillez vérifier votre connexion internet.',
      };
    } catch (e) {
      print(' Erreur inattendue dans createService: $e');
      return {
        'success': false,
        'message':
            'Une erreur inattendue est survenue. Veuillez réessayer plus tard.',
      };
    }
  }

  /// Met à jour un service existant
  /// [serviceId] : L'ID du service à mettre à jour
  /// Retourne la réponse du serveur avec les données mises à jour
  static Future<Map<String, dynamic>> updateService({
    required int serviceId,
    String? nom,
    String? description,
    double? prix,
    String? categorie,
  }) async {
    try {
      if (serviceId <= 0) {
        throw ArgumentError('ID de service invalide');
      }

      // Vérifier qu'au moins un champ est fourni pour la mise à jour
      if (nom == null &&
          description == null &&
          prix == null &&
          categorie == null) {
        throw ArgumentError('Aucune donnée de mise à jour fournie');
      }

      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {'endpoint': 'services', 'id': serviceId.toString()},
      );

      final Map<String, dynamic> updateData = {};
      if (nom != null && nom.trim().isNotEmpty) updateData['nom'] = nom.trim();
      if (description != null) updateData['description'] = description.trim();
      if (prix != null) {
        if (prix < 0) throw ArgumentError('Le prix ne peut pas être négatif');
        updateData['prix'] = prix;
      }
      if (categorie != null && categorie.trim().isNotEmpty) {
        updateData['categorie'] = categorie.trim();
      }

      print(' Mise à jour du service $serviceId...');
      print(' URL: $uri');
      print(' Données de mise à jour: $updateData');

      final response = await http
          .put(uri, headers: _headers, body: jsonEncode(updateData))
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () =>
                throw TimeoutException('La requête a pris trop de temps'),
          );

      print(' Réponse reçue - Statut: ${response.statusCode}');

      if (response.statusCode == 401) {
        final errorMsg = 'Session expirée, veuillez vous reconnecter';
        print(' $errorMsg');
        return {'success': false, 'message': errorMsg, 'shouldLogout': true};
      }

      if (response.body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        print('Service mis à jour avec succès');
      } else {
        print(' Échec de la mise à jour: ${responseData['message']}');
      }

      return responseData;
    } on TimeoutException catch (e) {
      print('⏱ Erreur de délai: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion.',
      };
    } on FormatException catch (e) {
      print(' Erreur de format: $e');
      return {
        'success': false,
        'message': 'Erreur de traitement des données reçues.',
      };
    } on ArgumentError catch (e) {
      print(' Erreur de validation: $e');
      return {
        'success': false,
        'message': e.message ?? 'Données de requête invalides',
      };
    } catch (e) {
      print(' Erreur inattendue dans updateService: $e');
      return {
        'success': false,
        'message': 'Une erreur est survenue lors de la mise à jour du service.',
      };
    }
  }

  /// Supprime un service existant
  /// [serviceId] : L'ID du service à supprimer
  /// Retourne un booléen indiquant le succès de l'opération
  static Future<Map<String, dynamic>> deleteService(int serviceId) async {
    if (serviceId <= 0) {
      return {'success': false, 'message': 'ID de service invalide'};
    }

    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {'endpoint': 'services', 'id': serviceId.toString()},
      );

      print('  Suppression du service $serviceId...');
      print(' URL: $uri');

      final response = await http
          .delete(uri, headers: _headers)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () =>
                throw TimeoutException('La requête a pris trop de temps'),
          );

      print(' Réponse reçue - Statut: ${response.statusCode}');

      if (response.statusCode == 401) {
        final errorMsg = 'Session expirée, veuillez vous reconnecter';
        print(' $errorMsg');
        return {'success': false, 'message': errorMsg, 'shouldLogout': true};
      }

      if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Service non trouvé ou déjà supprimé',
        };
      }

      if (response.body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        print('🗑️  Service supprimé avec succès');
      } else {
        print('❌ Échec de la suppression: ${responseData['message']}');
      }

      return responseData;
    } on TimeoutException catch (e) {
      print('⏱️ Erreur de délai: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion.',
      };
    } on FormatException catch (e) {
      print('❌ Erreur de format: $e');
      return {
        'success': false,
        'message': 'Erreur de traitement de la réponse du serveur.',
      };
    } catch (e) {
      print('❌ Erreur inattendue dans deleteService: $e');
      return {
        'success': false,
        'message': 'Une erreur est survenue lors de la suppression du service.',
      };
    }
  }

  /// Récupère tous les services disponibles
  /// Retourne une liste de tous les services ou une erreur
  static Future<Map<String, dynamic>> getAllServices() async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'services'});

      print(' Récupération de tous les services...');
      print(' URL: $uri');

      final response = await http
          .get(uri, headers: _headers)
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () =>
                throw TimeoutException('La requête a pris trop de temps'),
          );

      print(' Réponse reçue - Statut: ${response.statusCode}');

      if (response.statusCode == 401) {
        final errorMsg = 'Session expirée, veuillez vous reconnecter';
        print(' $errorMsg');
        return {'success': false, 'message': errorMsg, 'shouldLogout': true};
      }

      if (response.body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        final services = responseData['data'] ?? [];
        print(' ${services.length} services récupérés avec succès');
      } else {
        print('Aucun service trouvé ou erreur: ${responseData['message']}');
      }

      return responseData;
    } on TimeoutException catch (e) {
      print(' Erreur de délai: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion.',
      };
    } on FormatException catch (e) {
      print(' Erreur de format: $e');
      return {
        'success': false,
        'message': 'Erreur de traitement des données reçues.',
      };
    } catch (e) {
      print(' Erreur inattendue dans getAllServices: $e');
      return {
        'success': false,
        'message':
            'Une erreur est survenue lors de la récupération des services.',
      };
    }
  }

  /// Récupère un service par son identifiant
  /// [serviceId] : L'identifiant du service à récupérer
  /// Retourne les détails du service ou une erreur
  static Future<Map<String, dynamic>> getServiceById(int serviceId) async {
    if (serviceId <= 0) {
      return {'success': false, 'message': 'ID de service invalide'};
    }

    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {'endpoint': 'services', 'id': serviceId.toString()},
      );

      print('🔍 Récupération du service $serviceId...');
      print('📡 URL: $uri');

      final response = await http
          .get(uri, headers: _headers)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () =>
                throw TimeoutException('La requête a pris trop de temps'),
          );

      print('✅ Réponse reçue - Statut: ${response.statusCode}');

      if (response.statusCode == 401) {
        final errorMsg = 'Session expirée, veuillez vous reconnecter';
        print('🔒 $errorMsg');
        return {'success': false, 'message': errorMsg, 'shouldLogout': true};
      }

      if (response.statusCode == 404) {
        print('❌ Service non trouvé');
        return {
          'success': false,
          'message': 'Service non trouvé',
          'notFound': true,
        };
      }

      if (response.body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }

      final responseData = jsonDecode(response.body);

      if (responseData['success'] == true) {
        print('✅ Détails du service récupérés avec succès');
      } else {
        print('⚠️ Erreur lors de la récupération: ${responseData['message']}');
      }

      return responseData;
    } on TimeoutException catch (e) {
      print('⏱️ Erreur de délai: $e');
      return {
        'success': false,
        'message':
            'La requête a pris trop de temps. Veuillez vérifier votre connexion.',
      };
    } on FormatException catch (e) {
      print('❌ Erreur de format: $e');
      return {
        'success': false,
        'message': 'Erreur de traitement des données reçues.',
      };
    } catch (e) {
      print('❌ Erreur inattendue dans getServiceById: $e');
      return {
        'success': false,
        'message':
            'Une erreur est survenue lors de la récupération des détails du service.',
      };
    }
  }

  /// Récupérer les commandes d'un provider
  static Future<Map<String, dynamic>> getProviderCommandes(
    int providerId, {
    String? statut,
  }) async {
    try {
      final queryParams = {
        'endpoint': 'commandes',
        'provider_id': providerId.toString(),
      };

      if (statut != null) {
        queryParams['statut'] = statut;
      }

      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: queryParams);

      print(" Requête GET COMMANDES: $uri");

      final response = await http.get(uri, headers: _headers);

      print(" Réponse GET COMMANDES: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur getProviderCommandes: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  /// Créer une commande
  static Future<Map<String, dynamic>> createCommande({
    required int serviceId,
    required String nomClient,
    required String telephoneClient,
    required String adresseLivraison,
    double? latitudeLivraison,
    double? longitudeLivraison,
    String? instructionsSpeciales,
    DateTime? dateSouhaitee,
    TimeOfDay? heureSouhaitee,
    double? fraisLivraison,
    required String modePaiement,
  }) async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'commandes'});

      print(" Requête CREATE COMMANDE: $uri");

      final body = {
        "service_id": serviceId,
        "nom_client": nomClient,
        "telephone_client": telephoneClient,
        "adresse_livraison": adresseLivraison,
        "latitude_livraison": latitudeLivraison,
        "longitude_livraison": longitudeLivraison,
        "instructions_speciales": instructionsSpeciales,
        "date_souhaitee": dateSouhaitee?.toIso8601String(),
        "heure_souhaitee": heureSouhaitee != null
            ? "${heureSouhaitee.hour}:${heureSouhaitee.minute}:00"
            : null,
        "frais_livraison": fraisLivraison ?? 0,
        "mode_paiement": modePaiement,
      };

      final response = await http.post(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      print(" Réponse CREATE COMMANDE: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur createCommande: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  /// Mettre à jour le statut d'une commande
  static Future<Map<String, dynamic>> updateCommandeStatut(
    int commandeId,
    String statut, {
    int? deliveryId,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {'endpoint': 'commandes', 'id': commandeId.toString()},
      );

      print(" Requête UPDATE COMMANDE: $uri");

      final body = {
        "statut": statut,
        if (deliveryId != null) "delivery_id": deliveryId,
      };

      final response = await http.put(
        uri,
        headers: _headers,
        body: jsonEncode(body),
      );

      print(" Réponse UPDATE COMMANDE: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur updateCommandeStatut: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  // ========================
  // NOTIFICATIONS
  // ========================

  /// Récupérer les notifications d'un utilisateur
  static Future<Map<String, dynamic>> getNotifications({
    bool nonLuesSeulement = false,
  }) async {
    try {
      final queryParams = {
        'endpoint': 'notifications',
        'user_id': currentUserId.toString(),
      };

      if (nonLuesSeulement) {
        queryParams['non_lues'] = 'true';
      }

      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: queryParams);

      print(" Requête GET NOTIFICATIONS: $uri");

      final response = await http.get(uri, headers: _headers);

      print(" Réponse GET NOTIFICATIONS: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur getNotifications: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  /// Marquer une notification comme lue
  static Future<Map<String, dynamic>> markNotificationAsRead(
    int notificationId,
  ) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {
          'endpoint': 'notifications',
          'id': notificationId.toString(),
        },
      );

      final response = await http.put(
        uri,
        headers: _headers,
        body: jsonEncode({"id": notificationId}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur markNotificationAsRead: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  // ========================
  // LIVREURS PROCHES
  // ========================

  /// Rechercher les livreurs disponibles proches
  static Future<Map<String, dynamic>> getLivreursProches({
    required double latitude,
    required double longitude,
    int rayonKm = 10,
  }) async {
    try {
      final uri = Uri.parse("$baseUrl/api.php").replace(
        queryParameters: {
          'endpoint': 'livreurs-proches',
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'rayon': rayonKm.toString(),
        },
      );

      print(" Requête LIVREURS PROCHES: $uri");

      final response = await http.get(uri, headers: _headers);

      print(" Réponse LIVREURS PROCHES: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur getLivreursProches: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }

  /// Mettre à jour la position d'un livreur
  static Future<Map<String, dynamic>> updateLivreurPosition({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse(
        "$baseUrl/api.php",
      ).replace(queryParameters: {'endpoint': 'livreurs-position'});

      print(" Mise à jour position livreur: $uri");

      final response = await http.put(
        uri,
        headers: _headers,
        body: jsonEncode({'latitude': latitude, 'longitude': longitude}),
      );

      print(" Réponse mise à jour: ${response.statusCode}");

      return jsonDecode(response.body);
    } catch (e) {
      print(" Erreur updateLivreurPosition: $e");
      return {"success": false, "message": "Erreur : $e"};
    }
  }
}
