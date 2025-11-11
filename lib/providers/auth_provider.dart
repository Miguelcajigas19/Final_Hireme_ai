import 'package:flutter/material.dart';

import '../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isAuthenticated = false;
  bool _isLoading = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkAuthState();
    _listenToAuthChanges();
  }

  void _checkAuthState() {
    _isAuthenticated = _supabaseService.currentUser != null;
    notifyListeners();
  }

  void _listenToAuthChanges() {
    _supabaseService.authStateChanges.listen((event) {
      _isAuthenticated = event.session != null;
      notifyListeners();
    });
  }

  Future<bool> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabaseService.signUp(email, password);
      _isLoading = false;
      notifyListeners();
      return response.user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabaseService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return response.user != null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _supabaseService.signOut();
    _isAuthenticated = false;
    notifyListeners();
  }
}
