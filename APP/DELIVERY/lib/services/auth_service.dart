import 'package:flutter/foundation.dart';
import '../models/delivery.dart';

class AuthService extends ChangeNotifier {
  Delivery? _currentUser;

  Delivery? get currentUser => _currentUser;

  // Méthode pour définir l'utilisateur connecté
  void setUser(Delivery user) {
    _currentUser = user;
    notifyListeners();
  }

  // Méthode pour se déconnecter
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Vérifier si un utilisateur est connecté
  bool get isLoggedIn => _currentUser != null;
}
