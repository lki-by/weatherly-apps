import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? _email;

  bool get isLoggedIn => _email != null;
  String get email => _email ?? 'User';

  void register(String email, String password) {
    // No backend: store in memory only
    _email = email;
    notifyListeners();
  }

  void login(String email, String password) {
    _email = email;
    notifyListeners();
  }

  void logout() {
    _email = null;
    notifyListeners();
  }
}
