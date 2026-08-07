import 'package:flutter/material.dart';
import 'api_service.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  User? _user;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => ApiService().isAuthenticated;
  User? get user => _user;

  Future<void> init() async {
    await ApiService().init();
    if (isAuthenticated) {
      final success = await fetchProfile();
      if (!success) {
        await logout();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService().login(email, password);
    _isLoading = false;

    if (result['success']) {
      await fetchProfile();
      notifyListeners();
      return true;
    } else {
      _error = result['error'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService().register(email, username, password);
    _isLoading = false;

    if (result['success']) {
      await fetchProfile();
      notifyListeners();
      return true;
    } else {
      _error = result['error'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> googleLogin(String idToken) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await ApiService().googleLogin(idToken);
    _isLoading = false;

    if (result['success']) {
      await fetchProfile();
      notifyListeners();
      return true;
    } else {
      _error = result['error'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await ApiService().logout();
    _user = null;
    notifyListeners();
  }

  Future<bool> fetchProfile() async {
    final result = await ApiService().getProfile();
    if (result['success']) {
      _user = User.fromJson(result['data']['user']);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Optimistically deduct points locally and notify listeners.
  /// This does not replace the server call and is only used to make the UI
  /// feel responsive; a subsequent fetchProfile() call will re-sync state.
  void deductLocalPoints(int amount) {
    if (_user == null) return;
    final current = _user!.points;
    final updated = (current - amount).clamp(0, 999999999);
    _user = User(
      id: _user!.id,
      email: _user!.email,
      username: _user!.username,
      role: _user!.role,
      points: updated,
    );
    notifyListeners();
  }
}
