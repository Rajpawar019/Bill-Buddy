import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/app_user.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final DatabaseService _dbService = DatabaseService();
  AppUser? _user;
  bool _isLoading = false;
  bool _isInitialized = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _authService.user.listen((User? firebaseUser) async {
      // જો એપ પહેલીવાર ખૂલે તો જ ૩ સેકન્ડનો વેઈટ કરવો
      if (!_isInitialized) {
        await Future.delayed(const Duration(seconds: 3));
      }

      try {
        if (firebaseUser != null) {
          _user = await _authService.getCurrentUserData();
          if (_user == null) {
            _user = AppUser(
              uid: firebaseUser.uid,
              name: firebaseUser.displayName ?? 'User',
              email: firebaseUser.email ?? '',
              phone: '',
              profileImage: '',
              createdAt: DateTime.now(),
            );
          }
        } else {
          _user = null;
        }
      } catch (e) {
        debugPrint("Auth Listener Error: $e");
      } finally {
        _isInitialized = true;
        notifyListeners();
      }
    });
  }

  Future<void> updateProfileName(String newName) async {
    if (_user != null) {
      _isLoading = true;
      notifyListeners();
      await _dbService.updateUserName(_user!.uid, newName);
      _user = await _authService.getCurrentUserData();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signIn(email, password);
      _isLoading = false;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> register(String email, String password, String name, String phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      _isLoading = false;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }
}
