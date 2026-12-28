import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/local_user.dart';

class AuthService {
  static const _usersKey = 'local_users';
  static const _sessionKey = 'remembered_email';

  String _generateSalt() {
    final random = Random.secure();
    return base64Url.encode(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
  }

  String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<List<LocalUser>> _loadUsers(
    SharedPreferences preferences,
  ) async {
    final raw = preferences.getString(_usersKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => LocalUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveUsers(
    SharedPreferences preferences,
    List<LocalUser> users,
  ) async {
    await preferences.setString(
      _usersKey,
      jsonEncode(users.map((user) => user.toJson()).toList()),
    );
  }

  Future<String?> rememberedEmail() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_sessionKey);
  }

  Future<LocalUser?> findUser(String email) async {
    final normalized = email.trim().toLowerCase();
    final preferences = await SharedPreferences.getInstance();
    final users = await _loadUsers(preferences);
    for (final user in users) {
      if (user.email == normalized) return user;
    }
    return null;
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (name.trim().isEmpty) return 'Name is required.';
    if (normalized.isEmpty) return 'Email is required.';
    if (await findUser(normalized) != null) {
      return 'An account already exists for this email.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }

    final salt = _generateSalt();
    final user = LocalUser(
      name: name.trim(),
      email: normalized,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
    );
    final preferences = await SharedPreferences.getInstance();
    final users = await _loadUsers(preferences);
    users.add(user);
    await _saveUsers(preferences, users);
    return null;
  }

  Future<LocalUser?> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalized = email.trim().toLowerCase();
    final user = await findUser(normalized);
    if (user == null) return null;
    if (_hashPassword(password, user.passwordSalt) != user.passwordHash) {
      return null;
    }

    final preferences = await SharedPreferences.getInstance();
    if (rememberMe) {
      await preferences.setString(_sessionKey, normalized);
    } else {
      await preferences.remove(_sessionKey);
    }
    return user;
  }

  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionKey);
  }

  Future<String?> resetPassword({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    final preferences = await SharedPreferences.getInstance();
    final users = await _loadUsers(preferences);
    final index = users.indexWhere((user) => user.email == normalized);
    if (index == -1) return 'No local account exists for this email.';

    final salt = _generateSalt();
    users[index] = users[index].copyWith(
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
    );
    await _saveUsers(preferences, users);
    return null;
  }

  Future<void> updateProfile({
    required String email,
    required String name,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final users = await _loadUsers(preferences);
    final index = users.indexWhere((user) => user.email == email);
    if (index == -1) return;
    users[index] = users[index].copyWith(name: name.trim());
    await _saveUsers(preferences, users);
  }
}
