import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/db_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final DbService _db;

  User? _currentUser;
  AppUser? _appUser;
  bool _isLoading = false;
  String? _error;
  String? _phoneNumber;
  bool _isNewUser = false;

  AuthProvider(this._authService, this._db) {
    _currentUser = _authService.currentUser;
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  User? get currentUser => _currentUser;
  AppUser? get appUser => _appUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get phoneNumber => _phoneNumber;
  bool get isNewUser => _isNewUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> _onAuthStateChanged(AuthState state) async {
    _currentUser = state.session?.user;
    if (_currentUser != null) {
      _appUser = await _db.getUser(_currentUser!.id);
    } else {
      _appUser = null;
    }
    notifyListeners();
  }

  Future<void> sendOtp(String phoneNumber) async {
    _isLoading = true;
    _error = null;
    _phoneNumber = phoneNumber;
    notifyListeners();

    try {
      await _authService.sendOtp(phoneNumber);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String smsCode) async {
    if (_phoneNumber == null) {
      _error = '请先获取验证码';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.verifyOtp(smsCode);
      final uid = response.user?.id;
      if (uid != null) {
        final existingUser = await _db.getUser(uid);
        _isNewUser = existingUser == null;
      }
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

  Future<void> registerUser(String username) async {
    final user = _currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    final appUser = AppUser(
      uid: user.id,
      phoneNumber: user.phone ?? '',
      username: username,
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );
    await _db.createUser(appUser);
    _appUser = appUser;
    _isNewUser = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _appUser = null;
    _phoneNumber = null;
    _isNewUser = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _getErrorMessage(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('invalid phone') || msg.contains('phone')) {
      return '无效的手机号码';
    }
    if (msg.contains('too many') || msg.contains('rate limit')) {
      return '操作过于频繁，请稍后再试';
    }
    if (msg.contains('invalid') || msg.contains('token')) {
      return '验证码错误';
    }
    if (msg.contains('expired') || msg.contains('timeout')) {
      return '验证已过期，请重新获取';
    }
    return '操作失败，请重试';
  }
}
