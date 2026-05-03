import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/provider_model.dart';

class AuthService extends ChangeNotifier {
  ProviderModel? _currentUser;
  String? _token;

  ProviderModel? get currentUser => _currentUser;
  String? get token => _token;

  // Méthode pour définir l'utilisateur connecté
  void setUser(ProviderModel user, String token) async {
    _currentUser = user;
    _token = token;

    // Sauvegarder le token localement
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);

    notifyListeners();
  }

  // Méthode pour charger le token au démarrage
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  // Méthode pour se déconnecter
  Future<void> logout() async {
    _currentUser = null;
    _token = null;

    // Supprimer le token stocké
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    notifyListeners();
  }

  // Vérifier si un utilisateur est connecté
  bool get isLoggedIn => _currentUser != null && _token != null;
}
