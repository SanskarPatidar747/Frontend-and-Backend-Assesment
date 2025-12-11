import 'package:flutter/material.dart';
import '../api/auth_api_client.dart';
import '../api/note_api_client.dart';
import '../models/note.dart';
import '../models/user.dart';
import '../services/offline_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthApiClient _authApiClient = AuthApiClient();
  final OfflineStorageService _offlineStorage = OfflineStorageService();

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _loadSavedUser();
  }

  void _loadSavedUser() {
    final userMap = _offlineStorage.getCurrentUser();
    if (userMap != null) {
      _currentUser = User(
        userId: userMap['userId'],
        email: userMap['email'],
        fullName: userMap['fullName'],
      );
      notifyListeners();
    }
  }

  Future<bool> signup(String email, String password, String fullName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authApiClient.signup(email, password, fullName);
      if (response['success']) {
        _currentUser = User(
          userId: response['userId'],
          email: response['email'],
          fullName: response['fullName'],
        );
        await _offlineStorage.saveUser(response['userId'], response['email'], response['fullName']);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authApiClient.login(email, password);
      if (response['success']) {
        _currentUser = User(
          userId: response['userId'],
          email: response['email'],
          fullName: response['fullName'],
        );
        await _offlineStorage.saveUser(response['userId'], response['email'], response['fullName']);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authApiClient.logout();
      _currentUser = null;
      await _offlineStorage.clearUser();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
