import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Full-fledged authentication and user management service.
/// Supports multi-user local registration, persistent credentials, session management,
/// and instant demo exploration across Web, Desktop, and Mobile.
class AuthService extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'auth_is_logged_in';
  static const String _keyIsRegistered = 'auth_is_registered';
  static const String _keyUserName = 'auth_user_name';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserPassword = 'auth_user_password';
  static const String _keyRememberMe = 'auth_remember_me';
  static const String _keyUsersList = 'auth_registered_users_list';

  // Demo / Admin Authorized Credentials
  static const String webAuthorizedEmail = 'sachin.virmalwar@gmail.com';
  static const String webAuthorizedPassword = 'Incredible@08';
  static const String webAuthorizedName = 'Sachin Virmalwar';

  static const String demoUsername = 'ananya';
  static const String demoPassword = 'FireCalc@2025';
  static const String demoName = "Ananya's User";

  bool _isLoggedIn = false;
  bool _isRegistered = false;
  bool _rememberMe = true;
  bool _isDemoMode = false;
  String _userName = '';
  String _userEmail = '';

  bool get isLoggedIn => _isLoggedIn;
  bool get isRegistered => _isRegistered;
  bool get rememberMe => _rememberMe;
  bool get isDemoMode => _isDemoMode;
  String get userName => _userName;
  String get userEmail => _userEmail;

  /// Activates demo mode for unregistered/exploring users
  void enterDemoMode() {
    _isDemoMode = true;
    notifyListeners();
  }

  /// Exits demo mode and returns to login / register screen
  void exitDemoMode() {
    _isDemoMode = false;
    notifyListeners();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool(_keyRememberMe) ?? true;
    final storedLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    _isRegistered = prefs.getBool(_keyIsRegistered) ?? false;
    _userName = prefs.getString(_keyUserName) ?? '';
    _userEmail = prefs.getString(_keyUserEmail) ?? '';

    // If rememberMe is active and session was logged in, resume logged in state
    _isLoggedIn = _isRegistered && storedLoggedIn && _rememberMe;
    notifyListeners();
  }

  /// Full-fledged user registration: asks for Name, Email, and Password.
  /// Validates input format, guards against duplicate registrations, and saves credentials.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.isEmpty) {
      return 'Please enter your full name.';
    }
    if (cleanName.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (cleanEmail.isEmpty || !cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }

    final prefs = await SharedPreferences.getInstance();

    // Check existing registered users list
    final usersJson = prefs.getStringList(_keyUsersList) ?? [];
    final users = <Map<String, dynamic>>[];
    for (final str in usersJson) {
      try {
        final decoded = jsonDecode(str) as Map<String, dynamic>;
        users.add(decoded);
      } catch (_) {}
    }

    final alreadyExists = users.any(
      (u) => (u['email'] as String? ?? '').toLowerCase() == cleanEmail,
    );
    if (alreadyExists) {
      return 'An account with this email already exists. Please sign in instead.';
    }

    // Append new user to registered list
    final newUser = {
      'name': cleanName,
      'email': cleanEmail,
      'password': password,
      'registeredAt': DateTime.now().toIso8601String(),
    };
    users.add(newUser);
    await prefs.setStringList(
      _keyUsersList,
      users.map((u) => jsonEncode(u)).toList(),
    );

    // Save active registered user credentials
    await prefs.setString(_keyUserName, cleanName);
    await prefs.setString(_keyUserEmail, cleanEmail);
    await prefs.setString(_keyUserPassword, password);
    await prefs.setBool(_keyIsRegistered, true);
    await prefs.setBool(_keyRememberMe, rememberMe);
    await prefs.setBool(_keyIsLoggedIn, true);

    _userName = cleanName;
    _userEmail = cleanEmail;
    _rememberMe = rememberMe;
    _isRegistered = true;
    _isLoggedIn = true;
    _isDemoMode = false;
    notifyListeners();
    return null; // success
  }

  /// Sign in using registered email/username and password.
  Future<String?> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      return 'Please enter your email address or username.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }

    final prefs = await SharedPreferences.getInstance();

    // 1. Check in multi-user registered list
    final usersJson = prefs.getStringList(_keyUsersList) ?? [];
    for (final str in usersJson) {
      try {
        final u = jsonDecode(str) as Map<String, dynamic>;
        final userEmail = (u['email'] as String? ?? '').toLowerCase();
        if (userEmail == cleanEmail) {
          final userPassword = u['password'] as String? ?? '';
          if (userPassword == password) {
            final userName = u['name'] as String? ?? 'User';
            await prefs.setString(_keyUserName, userName);
            await prefs.setString(_keyUserEmail, userEmail);
            await prefs.setString(_keyUserPassword, userPassword);
            await prefs.setBool(_keyIsRegistered, true);
            await prefs.setBool(_keyRememberMe, rememberMe);
            await prefs.setBool(_keyIsLoggedIn, true);

            _userName = userName;
            _userEmail = userEmail;
            _rememberMe = rememberMe;
            _isRegistered = true;
            _isLoggedIn = true;
            _isDemoMode = false;
            notifyListeners();
            return null; // success
          } else {
            return 'Incorrect password. Please try again.';
          }
        }
      } catch (_) {}
    }

    // 2. Check local fallback in prefs
    final storedEmail = (prefs.getString(_keyUserEmail) ?? '').toLowerCase();
    final storedPassword = prefs.getString(_keyUserPassword) ?? '';
    final storedName = prefs.getString(_keyUserName) ?? 'User';

    if (storedEmail.isNotEmpty && storedEmail == cleanEmail) {
      if (storedPassword == password) {
        await prefs.setBool(_keyRememberMe, rememberMe);
        await prefs.setBool(_keyIsLoggedIn, true);
        _userName = storedName;
        _userEmail = storedEmail;
        _rememberMe = rememberMe;
        _isRegistered = true;
        _isLoggedIn = true;
        _isDemoMode = false;
        notifyListeners();
        return null;
      } else {
        return 'Incorrect password. Please try again.';
      }
    }

    // 3. Check demo / admin credentials
    if ((cleanEmail == 'ananya' || cleanEmail == 'ananya@aananya.in') && password == demoPassword) {
      await prefs.setBool(_keyRememberMe, rememberMe);
      await prefs.setBool(_keyIsLoggedIn, true);
      _userName = demoName;
      _userEmail = 'ananya@aananya.in';
      _rememberMe = rememberMe;
      _isRegistered = true;
      _isLoggedIn = true;
      _isDemoMode = false;
      notifyListeners();
      return null;
    }

    if (cleanEmail == webAuthorizedEmail.toLowerCase() && password == webAuthorizedPassword) {
      await prefs.setBool(_keyRememberMe, rememberMe);
      await prefs.setBool(_keyIsLoggedIn, true);
      _userName = webAuthorizedName;
      _userEmail = webAuthorizedEmail;
      _rememberMe = rememberMe;
      _isRegistered = true;
      _isLoggedIn = true;
      _isDemoMode = false;
      notifyListeners();
      return null;
    }

    return 'No account found with this email or password is incorrect. Please create an account.';
  }

  /// Update rememberMe preference
  Future<void> setRememberMe(bool value) async {
    _rememberMe = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, value);
    notifyListeners();
  }

  /// Log out from current session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    _isLoggedIn = false;
    _isDemoMode = false;
    notifyListeners();
  }
}
