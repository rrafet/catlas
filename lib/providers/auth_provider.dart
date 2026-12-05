import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _restore();
  }

  final AuthService _service = AuthService();

  AppUser? _user;
  bool _isLoading = true;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isSignedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  String get firstName {
    final name = _user?.displayName.trim() ?? '';
    return name.isEmpty ? '' : name.split(' ').first;
  }

  Future<void> _restore() async {
    try {
      _user = await _service.currentUser();
    } catch (_) {
      _user = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> signIn(String email, String password) async {
    try {
      _user = await _service.signIn(email, password);
      notifyListeners();
      return null;
    } catch (error) {
      return authErrorMessage(error);
    }
  }

  Future<String?> signUp(
    String displayName,
    String email,
    String password,
  ) async {
    try {
      _user = await _service.signUp(displayName, email, password);
      notifyListeners();
      return null;
    } catch (error) {
      return authErrorMessage(error);
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    _user = null;
    notifyListeners();
  }
}
