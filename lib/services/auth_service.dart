import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';

/// Unified multi-device authentication and user management service.
///
/// Uses Supabase Auth + PostgreSQL `public.profiles` when initialized so
/// accounts work simultaneously across Web, Android, iOS, and Windows Desktop,
/// and all registered members are discoverable for multi-user Habit Challenges.
/// Falls back cleanly to local `SharedPreferences` storage in offline/test environments.
class AuthService extends ChangeNotifier {
  static const String _keyIsLoggedIn = 'auth_is_logged_in';
  static const String _keyIsRegistered = 'auth_is_registered';
  static const String _keyUserName = 'auth_user_name';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserPassword = 'auth_user_password';
  static const String _keyRememberMe = 'auth_remember_me';
  static const String _keyUsersList = 'auth_registered_users_list_v2';
  static const String _keyLegacyUsersList = 'auth_registered_users_list';

  // Master / Admin Authorized Credentials (local fallback / reference)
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
  StreamSubscription<AuthState>? _authSub;

  bool get isLoggedIn => _isLoggedIn;
  bool get isRegistered => _isRegistered;
  bool get rememberMe => _rememberMe;
  bool get isDemoMode => _isDemoMode;
  String get userName => _currentUser?.name ?? _userName;
  String get userEmail => _currentUser?.email ?? _userEmail;

  /// True when Supabase cloud backend is configured and active.
  bool get isCloudMode => SupabaseConfig.client != null;

  /// True when currently signed in with a real cloud Supabase session.
  bool get isCloudAuthenticated =>
      SupabaseConfig.client?.auth.currentUser != null && !_isDemoMode;

  List<AppUser> get allUsers => List.unmodifiable(_allUsers);
  AppUser? get currentUser => _currentUser;
  String get currentUserId =>
      _currentUser?.id ?? (_isDemoMode ? 'demo_user' : 'guest_user');

  /// Activates demo mode for unregistered/exploring users.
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

  /// Exits demo mode and returns to login / register screen.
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

    final supabase = SupabaseConfig.client;
    if (supabase != null) {
      await _initCloudSession(supabase, prefs);
      return;
    }

    // Local / offline / test fallback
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

    if (_allUsers.isEmpty) {
      _seedDefaultDirectoryUsers();
      await _saveUsersList(prefs);
    }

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

  Future<void> _initCloudSession(
    SupabaseClient supabase,
    SharedPreferences prefs,
  ) async {
    final currentSession = supabase.auth.currentSession;

    // Respect the user's "Keep me signed in on this device" preference.
    // Supabase persists sessions in localStorage automatically, so if the user
    // unchecked "Keep me signed in", clear any stale persisted session on boot.
    if (currentSession != null && !_rememberMe) {
      try {
        await supabase.auth.signOut();
      } catch (e) {
        debugPrint('Supabase signOut on non-remembered session warning: $e');
      }
      await prefs.setBool(_keyIsLoggedIn, false);
      _isLoggedIn = false;
      _currentUser = null;
    }

    _authSub?.cancel();
    _authSub = supabase.auth.onAuthStateChange.listen((data) async {
      final event = data.event;
      final session = data.session;
      if (event == AuthChangeEvent.signedOut || session == null) {
        if (!_isDemoMode) {
          _isLoggedIn = false;
          _currentUser = null;
          notifyListeners();
        }
      } else if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.tokenRefreshed) {
        await _hydrateCloudUser(supabase, session.user, prefs);
      }
    });

    final activeSession = supabase.auth.currentSession;
    if (activeSession != null && _rememberMe) {
      await _hydrateCloudUser(supabase, activeSession.user, prefs);
    } else {
      _isLoggedIn = false;
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> _hydrateCloudUser(
    SupabaseClient supabase,
    User authUser,
    SharedPreferences prefs,
  ) async {
    final email = (authUser.email ?? '').toLowerCase();
    final meta = authUser.userMetadata ?? {};
    final fallbackName = (meta['name'] as String?)?.trim().isNotEmpty == true
        ? (meta['name'] as String).trim()
        : (email.contains('@') ? email.split('@').first : 'Member');

    AppUser resolvedUser = AppUser(
      id: authUser.id,
      name: fallbackName,
      email: email,
      bio: (meta['bio'] as String?)?.trim() ??
          'Living with intention and building daily consistency.',
      myWhy: (meta['my_why'] as String?)?.trim() ??
          'Showing up every day compounds into remarkable achievements.',
      avatarInitials: AppUser.computeInitials(fallbackName),
      registeredAt:
          DateTime.tryParse(authUser.createdAt) ?? DateTime.now(),
    );

    try {
      final existing = await supabase
          .from('profiles')
          .select()
          .eq('id', authUser.id)
          .maybeSingle();

      if (existing != null) {
        resolvedUser = _profileRowToAppUser(existing);
      } else {
        await supabase.from('profiles').upsert({
          'id': resolvedUser.id,
          'name': resolvedUser.name,
          'email': resolvedUser.email,
          'bio': resolvedUser.bio,
          'my_why': resolvedUser.myWhy,
          'avatar_initials': resolvedUser.avatarInitials,
        });
      }
    } catch (e) {
      debugPrint('Cloud profile hydrate warning: $e');
    }

    _currentUser = resolvedUser;
    _userName = resolvedUser.name;
    _userEmail = resolvedUser.email;
    _isLoggedIn = true;
    _isRegistered = true;
    _isDemoMode = false;

    await prefs.setString(_keyUserName, resolvedUser.name);
    await prefs.setString(_keyUserEmail, resolvedUser.email);
    await prefs.setBool(_keyIsRegistered, true);
    await prefs.setBool(_keyIsLoggedIn, true);

    await refreshDirectory();
    notifyListeners();
  }

  AppUser _profileRowToAppUser(Map<String, dynamic> row) {
    final name = (row['name'] as String?)?.trim() ?? 'Member';
    return AppUser(
      id: row['id'] as String,
      name: name,
      email: (row['email'] as String?) ?? '',
      bio: (row['bio'] as String?) ?? '',
      myWhy: (row['my_why'] as String?) ?? '',
      avatarInitials: (row['avatar_initials'] as String?)?.isNotEmpty == true
          ? row['avatar_initials'] as String
          : AppUser.computeInitials(name),
      registeredAt:
          DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
    );
  }

  /// Refreshes the shared platform user directory from Supabase `public.profiles`.
  Future<void> refreshDirectory() async {
    final supabase = SupabaseConfig.client;
    if (supabase == null || supabase.auth.currentUser == null) return;

    try {
      final rows = await supabase
          .from('profiles')
          .select()
          .order('name', ascending: true);

      final loaded = <AppUser>[];
      for (final item in rows) {
        loaded.add(_profileRowToAppUser(Map<String, dynamic>.from(item)));
      }

      if (_currentUser != null &&
          !loaded.any((u) => u.id == _currentUser!.id)) {
        loaded.insert(0, _currentUser!);
      }

      _allUsers = loaded;
      notifyListeners();
    } catch (e) {
      debugPrint('refreshDirectory warning: $e');
    }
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
        bio: 'Marathon runner & disciplined investor',
        myWhy: 'Consistent small daily efforts create extraordinary results.',
        avatarInitials: 'AV',
        registeredAt: DateTime(2025, 1, 2),
      ),
    ]);
  }

  /// Register a new unified user (works across Web, iOS, Android, and Desktop when cloud is active).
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
    if (cleanEmail.isEmpty ||
        !cleanEmail.contains('@') ||
        !cleanEmail.contains('.')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }

    final prefs = await SharedPreferences.getInstance();
    final effectiveBio = bio?.trim().isNotEmpty == true
        ? bio!.trim()
        : 'Living with intention and building daily consistency.';
    final effectiveMyWhy = myWhy?.trim().isNotEmpty == true
        ? myWhy!.trim()
        : 'Showing up every day compounds into remarkable achievements.';

    final supabase = SupabaseConfig.client;
    if (supabase != null) {
      try {
        _rememberMe = rememberMe;
        await prefs.setBool(_keyRememberMe, rememberMe);

        final response = await supabase.auth.signUp(
          email: cleanEmail,
          password: password,
          emailRedirectTo: 'https://www.aananya.in',
          data: {
            'name': cleanName,
            'bio': effectiveBio,
            'my_why': effectiveMyWhy,
          },
        );

        final authUser = response.user;
        if (authUser == null) {
          return 'Unable to create account right now. Please try again.';
        }

        // If Supabase returns an active session (email confirmation disabled), sign in immediately
        if (response.session != null) {
          try {
            await supabase.from('profiles').upsert({
              'id': authUser.id,
              'name': cleanName,
              'email': cleanEmail,
              'bio': effectiveBio,
              'my_why': effectiveMyWhy,
              'avatar_initials': AppUser.computeInitials(cleanName),
            });
          } catch (e) {
            debugPrint('Profile upsert after signup warning: $e');
          }

          await _hydrateCloudUser(supabase, authUser, prefs);
          return null;
        }

        // Email confirmation is enabled in Supabase project settings
        return 'Account created! Please check $cleanEmail for your aananya.in confirmation link, then sign in.';
      } on AuthException catch (e) {
        final msg = e.message.toLowerCase();
        if (msg.contains('already registered') ||
            msg.contains('already exists')) {
          return 'An account with this email already exists. Please sign in instead.';
        }
        return e.message;
      } catch (e) {
        return 'Could not connect to cloud auth. Please check your internet connection.';
      }
    }

    // Local / offline / test fallback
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
      bio: effectiveBio,
      myWhy: effectiveMyWhy,
      avatarInitials: AppUser.computeInitials(cleanName),
      registeredAt: DateTime.now(),
    );

    _allUsers.add(newUser);
    await _saveUsersList(prefs);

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
    return null;
  }

  /// Create a local directory member (offline/local testing; in cloud mode real peers sign up via Supabase Auth).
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

  /// Switch active logged-in user (used in offline/local directory testing).
  Future<void> switchActiveUser(String userId) async {
    if (isCloudAuthenticated) {
      // In cloud mode, account switching requires signing in with that account's credentials.
      return;
    }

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

  /// Update active user's profile details (syncs to Supabase `public.profiles` when cloud-authenticated).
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

    final supabase = SupabaseConfig.client;
    if (supabase != null && supabase.auth.currentUser != null && !_isDemoMode) {
      try {
        await supabase.from('profiles').upsert({
          'id': supabase.auth.currentUser!.id,
          'name': updated.name,
          'email': updated.email,
          'bio': updated.bio,
          'my_why': updated.myWhy,
          'avatar_initials': updated.avatarInitials,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (e) {
        debugPrint('Cloud profile update warning: $e');
      }
    }

    notifyListeners();
  }

  /// Sign in using email and password (multi-device Supabase Auth when cloud is active).
  Future<String?> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty) {
      return 'Please enter your email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }

    final prefs = await SharedPreferences.getInstance();
    final supabase = SupabaseConfig.client;

    if (supabase != null) {
      final resolvedEmail = cleanEmail == 'ananya' ? demoEmail : cleanEmail;
      try {
        _rememberMe = rememberMe;
        await prefs.setBool(_keyRememberMe, rememberMe);

        final response = await supabase.auth.signInWithPassword(
          email: resolvedEmail,
          password: password,
        );

        final authUser = response.user;
        if (authUser == null) {
          return 'Unable to sign in. Please verify your email and password.';
        }

        await _hydrateCloudUser(supabase, authUser, prefs);
        return null;
      } on AuthException catch (e) {
        final msg = e.message.toLowerCase();
        if (msg.contains('invalid login credentials')) {
          return 'Incorrect email or password. If you are new, please create an account.';
        }
        if (msg.contains('email not confirmed')) {
          return 'Please verify your email address from the confirmation link in your inbox first.';
        }
        return e.message;
      } catch (e) {
        return 'Could not connect to cloud authentication. Please check your internet connection.';
      }
    }

    // Local / offline / test fallback
    if (cleanEmail == webAuthorizedEmail.toLowerCase() &&
        password == webAuthorizedPassword) {
      return _completeLogin(
        prefs: prefs,
        email: webAuthorizedEmail,
        name: webAuthorizedName,
        password: webAuthorizedPassword,
        rememberMe: rememberMe,
      );
    }

    if ((cleanEmail == 'ananya' || cleanEmail == demoEmail) &&
        password == demoPassword) {
      return _completeLogin(
        prefs: prefs,
        email: demoEmail,
        name: demoName,
        password: demoPassword,
        rememberMe: rememberMe,
      );
    }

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

    final userIdx =
        _allUsers.indexWhere((u) => u.email.toLowerCase() == cleanEmail);
    if (userIdx != -1) {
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

  /// Update rememberMe preference.
  Future<void> setRememberMe(bool value) async {
    _rememberMe = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRememberMe, value);
    notifyListeners();
  }

  /// Log out from current session (signs out of Supabase on this device).
  Future<void> logout() async {
    final supabase = SupabaseConfig.client;
    if (supabase != null) {
      try {
        await supabase.auth.signOut();
      } catch (e) {
        debugPrint('Supabase signOut warning: $e');
      }
    }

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

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
