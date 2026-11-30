import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fire_calculator/models/habit_models.dart';
import 'package:fire_calculator/screens/habits/habits_main_screen.dart';
import 'package:fire_calculator/services/auth_service.dart';
import 'package:fire_calculator/services/habit_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('HabitsMainScreen renders clean launch state with zero default data and brand header',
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

    final habitService = HabitService(authService: authService);
    await habitService.init();

    await tester.pumpWidget(
      MaterialApp(
        home: HabitsMainScreen(
          authService: authService,
          habitService: habitService,
        ),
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

    // Verify clean launch: 0 default habits empty state
    expect(find.text('Today’s Consistency'), findsOneWidget);
    expect(find.text('No Habits Yet'), findsOneWidget);
    expect(find.text('Add a Habit'), findsOneWidget);

    // Check Zen Mode when 0 habits
    await tester.tap(find.text('Zen Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Complete Serenity'), findsOneWidget);

    // Check Progress View when 0 habits
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('12-Week Consistency Heatmap'), findsOneWidget);
    expect(find.text('No habits created yet. Start by adding a habit in the Today tab.'), findsOneWidget);

    // Check Teams & Challenges View
    await tester.tap(find.text('Teams & Challenges'));
    await tester.pumpAndSettle();
    expect(find.text('Accountability Feed'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Shared Challenges'), findsOneWidget);
    expect(find.text('No Team Activity Yet'), findsOneWidget);
    expect(find.text('Post Note'), findsOneWidget);

    // Switch to Teams sub-tab
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('No Teams Created Yet'), findsOneWidget);

    // Switch to Shared Challenges sub-tab
    await tester.tap(find.text('Shared Challenges'));
    await tester.pumpAndSettle();
    expect(find.text('No Group Challenges Yet'), findsOneWidget);

    // Check Profile / User Management View
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('MY WHY • CORE MOTIVATION'), findsOneWidget);
    expect(find.text('USER MANAGEMENT & CHALLENGE DIRECTORY'), findsOneWidget);
    expect(find.text('Add Member'), findsOneWidget);
    // Platform directory users from AuthService
    expect(find.text('Sachin Virmalwar'), findsWidgets);
    expect(find.text('Ananya Virmalwar'), findsWidgets);
  });

  testWidgets('HabitsMainScreen updates reactivity when a habit is added and checked in',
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

    final habitService = HabitService(authService: authService);
    await habitService.init();

    // Add a custom habit
    habitService.addHabit(
      title: 'Morning 5km Run',
      category: HabitCategory.run,
      stackingRoutine: 'After drinking 500ml water',
      targetFrequency: 'Daily',
      targetDurationMinutes: 30,
      targetMetricValue: 5.0,
      targetMetricUnit: 'km',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HabitsMainScreen(
          authService: authService,
          habitService: habitService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify habit appears in Today view
    expect(find.text('Morning 5km Run'), findsOneWidget);
    expect(find.text('After drinking 500ml water'), findsOneWidget);

    // Navigate to Zen Mode and verify focus card
    await tester.tap(find.text('Zen Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Morning 5km Run'), findsOneWidget);
    expect(find.text('CALM FOCUS TIMER'), findsOneWidget);
    expect(find.text('Mark as Done'), findsOneWidget);
    expect(find.text('Skip for Now'), findsOneWidget);

    // Mark as done in Zen Mode
    await tester.tap(find.text('Mark as Done'));
    await tester.pumpAndSettle();
    expect(find.text('Complete Serenity'), findsOneWidget);

    // Return to Progress and verify habit breakdown
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('HABIT-BY-HABIT BREAKDOWN'), findsOneWidget);
    expect(find.text('Morning 5km Run'), findsOneWidget);
  });
}
