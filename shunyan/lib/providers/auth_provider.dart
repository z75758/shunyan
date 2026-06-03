import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _auth;
  final DbService _db;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isNewUser = false;

  AuthProvider(this._auth, this._db) {
    _currentUser = _auth.currentUser;
  }

  AppUser? get currentUser => _currentUser;
  AppUser? get appUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isNewUser => _isNewUser;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> signIn(String account, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _auth.signIn(account, password);
      _isNewUser = false;
      _isLoading = false;
      if (user != null) {
        _currentUser = user;
        notifyListeners();
        return true;
      } else {
        _error = '账号或密码错误';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Step 1 of registration: assign an account number.
  Future<String> assignAccount() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final account = await _auth.assignAccount();
      _isNewUser = true;
      _isLoading = false;
      notifyListeners();
      return account;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Step 2 of registration: set password and username → complete registration.
  Future<bool> register(String account, String password, String username) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _auth.register(account, password, username);
      _isNewUser = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Restore session from persisted uid (PWA reload).
  Future<void> restoreSession() async {
    _currentUser = await _auth.restoreSession();
    notifyListeners();
  }

  Future<void> signOut() async {
    _auth.signOut();
    _currentUser = null;
    _isNewUser = false;
    notifyListeners();
  }

  Future<void> updateProfile({required String uid, required String username, String? bio}) async {
    await _db.updateUser(uid, {'username': username, 'bio': bio});
    _currentUser = await _db.getUser(uid);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _getErrorMessage(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('duplicate')) return '该用户名或账号已被使用';
    if (msg.contains('account limit')) return '账号已达上限';
    return '操作失败，请重试';
  }
}
