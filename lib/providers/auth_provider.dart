import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isAdmin = false;
  String _username = '';
  String _password = '';

  bool get isAdmin => _isAdmin;
  String get username => _username;
  String get password => _password;

  void login(String username, String password) {
    // In a real app, we might verify with a specialized login endpoint,
    // but here we just store creds and try to use them for requests.
    // If requests fail with 401/403, we rely on the UI to handle it or verify proactively.
    // For this simple port, we assume login 'succeeds' locally and we verify by fetching PDFs.
    _username = username;
    _password = password;
    _isAdmin = true;
    notifyListeners();
  }

  void logout() {
    _isAdmin = false;
    _username = '';
    _password = '';
    notifyListeners();
  }
}
