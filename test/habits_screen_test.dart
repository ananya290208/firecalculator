import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/screens/habits/habits_main_screen.dart';
import 'package:fire_calculator/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HabitsMainScreen renders calm aesthetic, navigation tabs, and switches views',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final authService = AuthService();
    await authService.init();

    await tester.pumpWidget(
      MaterialApp(
        home: HabitsMainScreen(authService: authService),
      ),
    );
    await tester.pumpAndSettle();

    // Verify brand header & subdomain
    expect(find.text('goodhabits'), findsOneWidget);
    expect(find.text('• aananya.in'), findsOneWidget);

    // Verify tabs
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Zen Mode'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Teams & Challenges'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify Today View content
    expect(find.text('Today’s Consistency'), findsOneWidget);
    expect(find.text('Morning 5km Run'), findsOneWidget);
    expect(find.text('Vinyasa Yoga & Breathwork'), findsOneWidget);

    // Navigate to Zen Mode
    await tester.tap(find.text('Zen Mode'));
    await tester.pumpAndSettle();
    expect(find.text('CALM FOCUS TIMER'), findsOneWidget);
    expect(find.text('Mark as Done'), findsOneWidget);
    expect(find.text('Skip for Now'), findsOneWidget);

    // Navigate to Progress
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('12-Week Consistency Heatmap'), findsOneWidget);
    expect(find.text('HABIT-BY-HABIT BREAKDOWN'), findsOneWidget);

    // Navigate to Teams & Challenges
    await tester.tap(find.text('Teams & Challenges'));
    await tester.pumpAndSettle();
    expect(find.text('Accountability Feed'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Shared Challenges'), findsOneWidget);

    // Navigate to Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('MY WHY • CORE MOTIVATION'), findsOneWidget);
    expect(find.text('DEV PERSONA SWITCHER'), findsOneWidget);
    expect(find.text('Ananya V.'), findsWidgets);
    expect(find.text('Aarav Patel'), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
  });
}
