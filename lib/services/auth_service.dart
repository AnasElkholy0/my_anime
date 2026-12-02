import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();
  static const _accountsKey = 'myanime.accounts';
  static const _currentUserKey = 'myanime.currentUser';
  Map<String, String> _accounts = {};
  String? currentUsername;

  Future<void> initialize() async {
    final preferences = await SharedPreferences.getInstance();
    final rawAccounts = preferences.getString(_accountsKey);
    if (rawAccounts != null) {
      try {
        final decoded = jsonDecode(rawAccounts);
        if (decoded is Map) _accounts = decoded.map((key, value) => MapEntry(key.toString(), value.toString()));
      } on FormatException {
        _accounts = {};
      }
    }
    final savedUser = preferences.getString(_currentUserKey);
    currentUsername = savedUser != null && _accounts.containsKey(savedUser) ? savedUser : null;
    if (currentUsername == null) await preferences.remove(_currentUserKey);
  }

  Future<String?> signUp(String username, String password) async {
    final name = username.trim();
    if (name.isEmpty) return 'Username cannot be empty';
    if (password.length < 6) return 'Password must contain at least 6 characters';
    if (_accounts.containsKey(name.toLowerCase())) return 'Username already exists';
    _accounts[name.toLowerCase()] = password;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_accountsKey, jsonEncode(_accounts));
    await _setCurrentUser(name.toLowerCase());
    return null;
  }

  Future<bool> logIn(String username, String password) async {
    final name = username.trim().toLowerCase();
    if (_accounts[name] != password) return false;
    await _setCurrentUser(name);
    return true;
  }

  Future<void> logOut() async {
    currentUsername = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_currentUserKey);
    notifyListeners();
  }

  Future<void> _setCurrentUser(String username) async {
    currentUsername = username;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_currentUserKey, username);
    notifyListeners();
  }
}
