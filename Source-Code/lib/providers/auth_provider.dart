import 'package:material_ui/material_ui.dart';

import '../models/local_user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service})
      : _service = service ?? AuthService();

  final AuthService _service;
  LocalUser? _currentUser;
  bool _loading = false;

  LocalUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get loading => _loading;

  Future<void> load() async {
    final email = await _service.rememberedEmail();
    if (email == null) return;
    _currentUser = await _service.findUser(email);
  }

  Future<bool> hasUser(String email) async =>
      await _service.findUser(email) != null;

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _loading = true;
    notifyListeners();
    final error = await _service.register(
      name: name,
      email: email,
      password: password,
    );
    _loading = false;
    notifyListeners();
    return error;
  }

  Future<String?> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _loading = true;
    notifyListeners();
    _currentUser = await _service.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    _loading = false;
    notifyListeners();
    if (_currentUser == null) {
      return 'Email or password is incorrect.';
    }
    return null;
  }

  Future<void> logout() async {
    await _service.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<String?> resetPassword({
    required String email,
    required String password,
  }) =>
      _service.resetPassword(email: email, password: password);

  Future<void> updateProfile(String name) async {
    final user = _currentUser;
    if (user == null) return;
    await _service.updateProfile(email: user.email, name: name);
    _currentUser = user.copyWith(name: name.trim());
    notifyListeners();
  }
}
