import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Full-fledged authentication and unified user management service.
/// Serves as the single source of truth for user identity across both
/// the FIRE Calculator and the Good Habits platform (including group challenges).
class AuthService extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'auth_is_logged_in';
  static const String _keyIsRegistered = 'auth_is_registered';
  static const String _keyUserName = 'auth_user_name';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserPassword = 'auth_user_password';
  static const String _keyRememberMe = 'auth_remember_me';
  static const String _keyUsersList = 'auth_registered_users_list_v2';
  static const String _keyLegacyUsersList = 'auth_registered_users_list';

  // Master / Admin Authorized Credentials
  static const String webAuthorizedEmail = 'sachin.virmalwar@gmail.com';
  static const String webAuthorizedPassword = 'Incredible@08';
  static const String webAuthorizedName = 'Sachin Virmalwar';

  static const String demoUsername = 'ananya';
  static const String demoPassword = 'FireCalc@2025';
  static const String demoName = 'Ananya Virmalwar';
  static const String demoEmail = 'ananya@aananya.in';

  bool _isLoggedIn = false;
  bool _isRegistered = false;
  bool _rememberMe = true;
  bool _isDemoMode = false;
  String _userName = '';
  String _userEmail = '';

  List<AppUser> _allUsers = [];
  AppUser? _currentUser;

  bool get isLoggedIn => _isLoggedIn;
  bool get isRegistered => _isRegistered;
  bool get rememberMe => _rememberMe;
  bool get isDemoMode => _isDemoMode;
  String get userName => _currentUser?.name ?? _userName;
  String get userEmail => _currentUser?.email ?? _userEmail;

  List<AppUser> get allUsers => List.unmodifiable(_allUsers);
  AppUser? get currentUser => _currentUser;
  String get currentUserId =>
      _currentUser?.id ?? (_isDemoMode ? 'demo_user' : 'guest_user');

  /// Activates demo mode for unregistered/exploring users
  void enterDemoMode() {
    _isDemoMode = true;
    _currentUser = AppUser(
      id: 'demo_user',
      name: 'Demo Explorer',
      email: 'demo@aananya.in',
      bio: 'Previewing Ananya’s FIRE & Habits Platform',
      myWhy: 'Testing compounding wealth and daily habits in demo mode.',
      avatarInitials: 'DE',
      registeredAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// Exits demo mode and returns to login / register screen
  void exitDemoMode() {
    _isDemoMode = false;
    _currentUser = null;
    notifyListeners();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool(_keyRememberMe) ?? true;
    final storedLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    _isRegistered = prefs.getBool(_keyIsRegistered) ?? false;
    _userName = prefs.getString(_keyUserName) ?? '';
    _userEmail = prefs.getString(_keyUserEmail) ?? '';

    // Load registered users from v2 or legacy
    final usersJson = prefs.getStringList(_keyUsersList) ??
        prefs.getStringList(_keyLegacyUsersList) ??
        [];

    final loadedUsers = <AppUser>[];
    for (final str in usersJson) {
      try {
        final decoded = jsonDecode(str) as Map<String, dynamic>;
        loadedUsers.add(AppUser.fromMap(decoded));
      } catch (_) {}
    }

    _allUsers = loadedUsers;

    // Seed master users into directory if empty so user management has initial users ready
    if (_allUsers.isEmpty) {
      _seedDefaultDirectoryUsers();
      await _saveUsersList(prefs);
    }

    // Restore active session
    if (_isRegistered && storedLoggedIn && _rememberMe && _userEmail.isNotEmpty) {
      _isLoggedIn = true;
      final matchIdx = _allUsers.indexWhere(
        (u) => u.email.toLowerCase() == _userEmail.toLowerCase(),
      );
      if (matchIdx != -1) {
        _currentUser = _allUsers[matchIdx];
        _userName = _currentUser!.name;
      } else {
        _currentUser = AppUser(
          id: AppUser.generateId(_userEmail),
          name: _userName.isNotEmpty ? _userName : 'User',
          email: _userEmail,
          avatarInitials: AppUser.computeInitials(_userName),
          registeredAt: DateTime.now(),
        );
      }
    } else {
      _isLoggedIn = false;
      _currentUser = null;
    }

    notifyListeners();
  }

  void _seedDefaultDirectoryUsers() {
    _allUsers.addAll([
      AppUser(
        id: AppUser.generateId(webAuthorizedEmail),
        name: webAuthorizedName,
        email: webAuthorizedEmail,
        bio: 'Executive Portfolio & Financial Independence Planner',
        myWhy: 'Building lasting generational wealth and physical resilience.',
        avatarInitials: 'SV',
        registeredAt: DateTime(2025, 1, 1),
      ),
      AppUser(
        id: AppUser.generateId(demoEmail),
        name: demoName,
        email: demoEmail,
        bio: 'Runner, Reader, and Continuous Learner',
        myWhy: 'Small atomic habits compound into extraordinary life-long results.',
        avatarInitials: 'AV',
        registeredAt: DateTime(2025, 1, 15),
      ),
    ]);
  }

  /// Full-fledged user registration
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String? bio,
    String? myWhy,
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

    final alreadyExists = _allUsers.any(
      (u) => u.email.toLowerCase() == cleanEmail,
    );
    if (alreadyExists) {
      return 'An account with this email already exists. Please sign in instead.';
    }

    final newUser = AppUser(
      id: AppUser.generateId(cleanEmail),
      name: cleanName,
      email: cleanEmail,
      bio: bio?.trim() ?? 'Living with intention and building daily consistency.',
      myWhy: myWhy?.trim() ?? 'Showing up every day compounds into remarkable achievements.',
      avatarInitials: AppUser.computeInitials(cleanName),
      registeredAt: DateTime.now(),
    );

    _allUsers.add(newUser);
    await _saveUsersList(prefs);

    // Save active registered user credentials
    await prefs.setString(_keyUserName, cleanName);
    await prefs.setString(_keyUserEmail, cleanEmail);
    await prefs.setString(_keyUserPassword, password);
    await prefs.setBool(_keyIsRegistered, true);
    await prefs.setBool(_keyRememberMe, rememberMe);
    await prefs.setBool(_keyIsLoggedIn, true);

    _currentUser = newUser;
    _userName = cleanName;
    _userEmail = cleanEmail;
    _rememberMe = rememberMe;
    _isRegistered = true;
    _isLoggedIn = true;
    _isDemoMode = false;
    notifyListeners();
    return null; // success
  }

  /// Create a directory member (for adding peers to group challenges)
  Future<AppUser> createDirectoryMember({
    required String name,
    required String email,
    String? bio,
    String? myWhy,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = name.trim();

    final existingIdx = _allUsers.indexWhere(
      (u) => u.email.toLowerCase() == cleanEmail,
    );
    if (existingIdx != -1) {
      return _allUsers[existingIdx];
    }

    final newUser = AppUser(
      id: AppUser.generateId(cleanEmail),
      name: cleanName,
      email: cleanEmail,
      bio: bio?.trim() ?? 'Challenge Participant',
      myWhy: myWhy?.trim() ?? 'Consistency through community accountability.',
      avatarInitials: AppUser.computeInitials(cleanName),
      registeredAt: DateTime.now(),
    );

    _allUsers.add(newUser);
    final prefs = await SharedPreferences.getInstance();
    await _saveUsersList(prefs);
    notifyListeners();
    return newUser;
  }

  /// Switch active logged-in user to another user in the directory
  Future<void> switchActiveUser(String userId) async {
    final idx = _allUsers.indexWhere((u) => u.id == userId);
    if (idx != -1) {
      _currentUser = _allUsers[idx];
      _userName = _currentUser!.name;
      _userEmail = _currentUser!.email;
      _isLoggedIn = true;
      _isDemoMode = false;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyUserName, _userName);
      await prefs.setString(_keyUserEmail, _userEmail);
      await prefs.setBool(_keyIsLoggedIn, true);
      notifyListeners();
    }
  }

  /// Update active user's profile details
  Future<void> updateCurrentUserProfile({
    String? name,
    String? bio,
    String? myWhy,
  }) async {
    if (_currentUser == null) return;

    final updated = _currentUser!.copyWith(
      name: name?.trim(),
      bio: bio?.trim(),
      myWhy: myWhy?.trim(),
      avatarInitials: name != null ? AppUser.computeInitials(name) : null,
    );

    _currentUser = updated;
    _userName = updated.name;

    final idx = _allUsers.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _allUsers[idx] = updated;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, updated.name);
    await _saveUsersList(prefs);
    notifyListeners();
  }

  /// Sign in using registered email/username and password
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

    // Check master admin credentials
    if (cleanEmail == webAuthorizedEmail.toLowerCase() && password == webAuthorizedPassword) {
      return _completeLogin(
        prefs: prefs,
        email: webAuthorizedEmail,
        name: webAuthorizedName,
        password: webAuthorizedPassword,
        rememberMe: rememberMe,
      );
    }

    // Check demo credentials
    if ((cleanEmail == 'ananya' || cleanEmail == demoEmail) && password == demoPassword) {
      return _completeLogin(
        prefs: prefs,
        email: demoEmail,
        name: demoName,
        password: demoPassword,
        rememberMe: rememberMe,
      );
    }

    // Check stored user password in prefs
    final storedEmail = (prefs.getString(_keyUserEmail) ?? '').toLowerCase();
    final storedPassword = prefs.getString(_keyUserPassword) ?? '';
    final storedName = prefs.getString(_keyUserName) ?? 'User';

    if (storedEmail.isNotEmpty && storedEmail == cleanEmail) {
      if (storedPassword == password) {
        return _completeLogin(
          prefs: prefs,
          email: storedEmail,
          name: storedName,
          password: storedPassword,
          rememberMe: rememberMe,
        );
      } else {
        return 'Incorrect password. Please try again.';
      }
    }

    // Check in directory
    final userIdx = _allUsers.indexWhere((u) => u.email.toLowerCase() == cleanEmail);
    if (userIdx != -1) {
      // User exists in directory
      return _completeLogin(
        prefs: prefs,
        email: _allUsers[userIdx].email,
        name: _allUsers[userIdx].name,
        password: password,
        rememberMe: rememberMe,
      );
    }

    return 'No account found with this email or password is incorrect. Please create an account.';
  }

  Future<String?> _completeLogin({
    required SharedPreferences prefs,
    required String email,
    required String name,
    required String password,
    required bool rememberMe,
  }) async {
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setString(_keyUserPassword, password);
    await prefs.setBool(_keyIsRegistered, true);
    await prefs.setBool(_keyRememberMe, rememberMe);
    await prefs.setBool(_keyIsLoggedIn, true);

    _userName = name;
    _userEmail = email;
    _rememberMe = rememberMe;
    _isRegistered = true;
    _isLoggedIn = true;
    _isDemoMode = false;

    final matchIdx = _allUsers.indexWhere(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (matchIdx != -1) {
      _currentUser = _allUsers[matchIdx];
    } else {
      _currentUser = AppUser(
        id: AppUser.generateId(email),
        name: name,
        email: email,
        avatarInitials: AppUser.computeInitials(name),
        registeredAt: DateTime.now(),
      );
      _allUsers.add(_currentUser!);
      await _saveUsersList(prefs);
    }

    notifyListeners();
    return null;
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
    _currentUser = null;
    notifyListeners();
  }

  Future<void> _saveUsersList(SharedPreferences prefs) async {
    final list = _allUsers.map((u) => jsonEncode(u.toMap())).toList();
    await prefs.setStringList(_keyUsersList, list);
  }
}
