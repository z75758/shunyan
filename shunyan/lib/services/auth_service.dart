import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'db_service.dart';

class AuthService {
  final DbService _db;
  static const _keyUid = 'shunyan_uid';

  AuthService(this._db);

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Assign a new 8-digit account number (atomically via DB RPC).
  Future<String> assignAccount() => _db.assignAccount();

  /// Register: account + password + username → AppUser (auto-logged in).
  Future<AppUser> register(String account, String password, String username) async {
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    final user = await _db.registerUser(account, username, hash, salt);
    _currentUser = user;
    await _persistUid(user.uid);
    return user;
  }

  /// Sign in with account + password. Returns null if invalid.
  Future<AppUser?> signIn(String account, String password) async {
    final salt = await _db.getPasswordSalt(account);
    if (salt == null) return null;

    final hash = _hashPassword(password, salt);
    _currentUser = await _db.verifyPassword(account, hash, salt);
    if (_currentUser != null) await _persistUid(_currentUser!.uid);
    return _currentUser;
  }

  /// Sign out current user.
  Future<void> signOut() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUid);
  }

  /// Try to restore session from persisted uid (for PWA page reload).
  Future<AppUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final uid = prefs.getString(_keyUid);
    if (uid != null) {
      _currentUser = await _db.getUser(uid);
    }
    return _currentUser;
  }

  Future<void> _persistUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUid, uid);
  }

  String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64Url.encode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode(salt + password);
    return sha256.convert(bytes).toString();
  }
}
