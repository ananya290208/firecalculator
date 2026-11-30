import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService Local Authentication Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Initial state: not registered and not logged in', () async {
      final auth = AuthService();
      await auth.init();

      expect(auth.isRegistered, false);
      expect(auth.isLoggedIn, false);
      expect(auth.userName, '');
      expect(auth.userEmail, '');
    });

    test('Registration saves credentials locally and logs in', () async {
      final auth = AuthService();
      await auth.init();

      final err = await auth.register(
        name: 'Amit Patel',
        email: 'amit@example.com',
        password: 'password123',
      );

      expect(err, isNull);
      expect(auth.isRegistered, true);
      expect(auth.isLoggedIn, true);
      expect(auth.userName, 'Amit Patel');
      expect(auth.userEmail, 'amit@example.com');
    });

    test('Login fails with invalid password, succeeds with correct password', () async {
      final auth = AuthService();
      await auth.init();

      await auth.register(
        name: 'Priya Sharma',
        email: 'priya@example.com',
        password: 'secretPassword',
      );

      await auth.logout();
      expect(auth.isLoggedIn, false);

      // Wrong password
      final wrongErr = await auth.login(
        email: 'priya@example.com',
        password: 'wrongPassword',
      );
      expect(wrongErr, contains('Incorrect password'));
      expect(auth.isLoggedIn, false);

      // Correct password
      final successErr = await auth.login(
        email: 'priya@example.com',
        password: 'secretPassword',
      );
      expect(successErr, isNull);
      expect(auth.isLoggedIn, true);
    });

    test('Login is remembered on subsequent access (app relaunch)', () async {
      // 1. First session: user registers and logs in with rememberMe: true (default)
      final session1 = AuthService();
      await session1.init();
      await session1.register(
        name: 'Rohan Mehra',
        email: 'rohan@example.com',
        password: 'mypassword',
        rememberMe: true,
      );
      expect(session1.isLoggedIn, true);

      // 2. Second session: simulate reopening the app (new AuthService instance)
      final session2 = AuthService();
      await session2.init();
      expect(session2.isRegistered, true);
      expect(session2.isLoggedIn, true);
      expect(session2.userName, 'Rohan Mehra');
      expect(session2.userEmail, 'rohan@example.com');

      // 3. User logs out
      await session2.logout();
      expect(session2.isLoggedIn, false);

      // 4. Third session: reopening app after explicit logout requires login
      final session3 = AuthService();
      await session3.init();
      expect(session3.isRegistered, true);
      expect(session3.isLoggedIn, false);
      expect(session3.userEmail, 'rohan@example.com'); // email prefilled for quick login

      // 5. Re-login with rememberMe: true
      final loginErr = await session3.login(
        email: 'rohan@example.com',
        password: 'mypassword',
        rememberMe: true,
      );
      expect(loginErr, isNull);
      expect(session3.isLoggedIn, true);

      // 6. Fourth session: reopening app after login stays logged in
      final session4 = AuthService();
      await session4.init();
      expect(session4.isLoggedIn, true);
    });

    test('Web credentials constants match required user id and password', () {
      expect(AuthService.webAuthorizedEmail, 'sachin.virmalwar@gmail.com');
      expect(AuthService.webAuthorizedPassword, 'Incredible@08');
      expect(AuthService.webAuthorizedName, 'Sachin Virmalwar');
    });

    test('Demo mode: enterDemoMode and exitDemoMode toggle isDemoMode state cleanly', () {
      final auth = AuthService();
      expect(auth.isDemoMode, false);

      auth.enterDemoMode();
      expect(auth.isDemoMode, true);
      expect(auth.isLoggedIn, false);

      auth.exitDemoMode();
      expect(auth.isDemoMode, false);
      expect(auth.isLoggedIn, false);
    });

    test('Logging in or registering deactivates demo mode', () async {
      final auth = AuthService();
      await auth.init();

      auth.enterDemoMode();
      expect(auth.isDemoMode, true);

      await auth.register(
        name: 'Demo Tester',
        email: 'tester@example.com',
        password: 'pass1234password',
      );
      expect(auth.isDemoMode, false);
      expect(auth.isLoggedIn, true);

      // Re-enter demo and logout
      auth.enterDemoMode();
      expect(auth.isDemoMode, true);
      await auth.logout();
      expect(auth.isDemoMode, false);
    });

    test('Full-fledged registration validates name, email format, password length, and duplicate emails', () async {
      final auth = AuthService();
      await auth.init();

      // Empty name
      final errEmptyName = await auth.register(
        name: ' ',
        email: 'user@example.com',
        password: 'password123',
      );
      expect(errEmptyName, contains('full name'));

      // Invalid email
      final errInvalidEmail = await auth.register(
        name: 'Vikram',
        email: 'invalid-email',
        password: 'password123',
      );
      expect(errInvalidEmail, contains('valid email'));

      // Short password (< 6 chars)
      final errShortPassword = await auth.register(
        name: 'Vikram',
        email: 'vikram@example.com',
        password: '123',
      );
      expect(errShortPassword, contains('at least 6 characters'));

      // Successful registration
      final successErr = await auth.register(
        name: 'Vikram Nair',
        email: 'vikram@example.com',
        password: 'securePassword2025',
      );
      expect(successErr, isNull);
      expect(auth.isRegistered, true);
      expect(auth.isLoggedIn, true);
      expect(auth.userName, 'Vikram Nair');
      expect(auth.userEmail, 'vikram@example.com');

      // Duplicate registration with same email
      final duplicateErr = await auth.register(
        name: 'Vikram Another',
        email: 'vikram@example.com',
        password: 'newPassword123',
      );
      expect(duplicateErr, contains('already exists'));

      // Multi-user support: second user registration
      final user2Err = await auth.register(
        name: 'Ananya Deshmukh',
        email: 'ananya.d@aananya.in',
        password: 'mySecretPass2025',
      );
      expect(user2Err, isNull);
      expect(auth.userName, 'Ananya Deshmukh');

      // Logout and test login for first user
      await auth.logout();
      expect(auth.isLoggedIn, false);

      final loginUser1 = await auth.login(
        email: 'vikram@example.com',
        password: 'securePassword2025',
      );
      expect(loginUser1, isNull);
      expect(auth.isLoggedIn, true);
      expect(auth.userName, 'Vikram Nair');

      // Logout and test login for second user
      await auth.logout();
      final loginUser2 = await auth.login(
        email: 'ananya.d@aananya.in',
        password: 'mySecretPass2025',
      );
      expect(loginUser2, isNull);
      expect(auth.isLoggedIn, true);
      expect(auth.userName, 'Ananya Deshmukh');
    });

    test('Unified User Management: directory, adding members, switching active user, and updating profile', () async {
      final auth = AuthService();
      await auth.init();

      // Check default directory users seeded
      expect(auth.allUsers.length, greaterThanOrEqualTo(2));
      expect(auth.allUsers.any((u) => u.email == 'sachin.virmalwar@gmail.com'), isTrue);
      expect(auth.allUsers.any((u) => u.email == 'ananya@aananya.in'), isTrue);

      // Add a directory member
      final newMember = await auth.createDirectoryMember(
        name: 'Rohan Sharma',
        email: 'rohan.sharma@aananya.in',
        bio: 'Fitness and FIRE enthusiast',
        myWhy: 'Retire by 40 with calm daily habits',
      );
      expect(newMember, isNotNull);
      expect(auth.allUsers.any((u) => u.id == newMember.id), isTrue);

      // Switch active user to new member
      await auth.switchActiveUser(newMember.id);
      expect(auth.currentUserId, newMember.id);
      expect(auth.currentUser!.name, 'Rohan Sharma');
      expect(auth.currentUser!.bio, 'Fitness and FIRE enthusiast');
      expect(auth.userName, 'Rohan Sharma');

      // Update current user profile
      await auth.updateCurrentUserProfile(
        name: 'Rohan S. (Pro)',
        bio: 'Ultra-runner & FIRE seeker',
        myWhy: 'Daily discipline yields financial and physical freedom',
      );
      expect(auth.currentUser!.name, 'Rohan S. (Pro)');
      expect(auth.currentUser!.bio, 'Ultra-runner & FIRE seeker');
      expect(auth.currentUser!.myWhy, contains('Daily discipline'));
    });
  });
}
