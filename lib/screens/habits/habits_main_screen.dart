import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/habit_service.dart';
import '../../theme/app_theme.dart';
import 'habit_profile_view.dart';
import 'progress_view.dart';
import 'teams_challenges_view.dart';
import 'today_view.dart';
import 'zen_mode_view.dart';

enum HabitTab {
  today,
  zenMode,
  progress,
  teams,
  profile,
}

extension HabitTabDetails on HabitTab {
  String get title {
    switch (this) {
      case HabitTab.today:
        return 'Today';
      case HabitTab.zenMode:
        return 'Zen Mode';
      case HabitTab.progress:
        return 'Progress';
      case HabitTab.teams:
        return 'Teams & Challenges';
      case HabitTab.profile:
        return 'Profile';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitTab.today:
        return Icons.wb_sunny_outlined;
      case HabitTab.zenMode:
        return Icons.self_improvement_rounded;
      case HabitTab.progress:
        return Icons.insights_rounded;
      case HabitTab.teams:
        return Icons.groups_outlined;
      case HabitTab.profile:
        return Icons.person_outline_rounded;
    }
  }

  IconData get selectedIcon {
    switch (this) {
      case HabitTab.today:
        return Icons.wb_sunny_rounded;
      case HabitTab.zenMode:
        return Icons.self_improvement_rounded;
      case HabitTab.progress:
        return Icons.insights_rounded;
      case HabitTab.teams:
        return Icons.groups_rounded;
      case HabitTab.profile:
        return Icons.person_rounded;
    }
  }
}

class HabitsMainScreen extends StatefulWidget {
  final AuthService? authService;
  final HabitService? habitService;
  final VoidCallback? onNavigateToHome;

  const HabitsMainScreen({
    super.key,
    this.authService,
    this.habitService,
    this.onNavigateToHome,
  });

  @override
  State<HabitsMainScreen> createState() => _HabitsMainScreenState();
}

class _HabitsMainScreenState extends State<HabitsMainScreen> {
  late final HabitService _habitService;
  late final bool _ownsHabitService;
  HabitTab _activeTab = HabitTab.today;

  @override
  void initState() {
    super.initState();
    if (widget.habitService != null) {
      _habitService = widget.habitService!;
      _ownsHabitService = false;
    } else {
      _habitService = HabitService(authService: widget.authService);
      _ownsHabitService = true;
    }
  }

  @override
  void dispose() {
    if (_ownsHabitService) {
      _habitService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _habitService,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final bool isDesktop = constraints.maxWidth >= 768;

            return Scaffold(
              backgroundColor: const Color(0xFFFDFBF7), // Warm Neutral Zen Surface
              appBar: _buildHabitsAppBar(isDesktop),
              body: SafeArea(
                child: _buildActiveTabContent(),
              ),
              bottomNavigationBar: isDesktop ? null : _buildMobileBottomBar(),
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildHabitsAppBar(bool isDesktop) {
    final user = _habitService.currentUser;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 1,
      titleSpacing: 16,
      title: InkWell(
        onTap: widget.onNavigateToHome,
        borderRadius: BorderRadius.circular(8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.onNavigateToHome != null) ...[
              const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: AppTheme.primaryNavy,
              ),
              const SizedBox(width: 8),
            ],
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFDCFCE7)),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: Color(0xFF16A34A),
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'goodhabits',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryNavy,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      '• aananya.in',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (isDesktop) ...[
          // Desktop Navigation Tabs in Header
          Row(
            mainAxisSize: MainAxisSize.min,
            children: HabitTab.values.map((tab) {
              final isSelected = _activeTab == tab;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TextButton.icon(
                  onPressed: () => setState(() => _activeTab = tab),
                  style: TextButton.styleFrom(
                    foregroundColor: isSelected
                        ? const Color(0xFF16A34A)
                        : AppTheme.textMuted,
                    backgroundColor: isSelected
                        ? const Color(0xFFF0FDF4)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: Icon(
                    isSelected ? tab.selectedIcon : tab.icon,
                    size: 16,
                  ),
                  label: Text(
                    tab.title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(width: 8),
        ],

        // Cloud Sync Refresh Button (visible when signed in via Supabase)
        if (_habitService.isCloudActive) ...[
          IconButton(
            tooltip: 'Sync across devices',
            onPressed: _habitService.isSyncing
                ? null
                : () => _habitService.syncFromCloud(),
            icon: _habitService.isSyncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF16A34A),
                    ),
                  )
                : const Icon(
                    Icons.sync_rounded,
                    size: 20,
                    color: Color(0xFF16A34A),
                  ),
          ),
        ],

        // Persona Pill Button
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: InkWell(
            onTap: () => setState(() => _activeTab = HabitTab.profile),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: const Color(0xFFDCFCE7),
                    child: Text(
                      user.avatarInitials,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    user.name.split(' ').first,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: AppTheme.borderLight),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    switch (_activeTab) {
      case HabitTab.today:
        return TodayView(
          habitService: _habitService,
          onNavigateToZen: () => setState(() => _activeTab = HabitTab.zenMode),
        );
      case HabitTab.zenMode:
        return ZenModeView(
          habitService: _habitService,
          onExitZen: () => setState(() => _activeTab = HabitTab.today),
        );
      case HabitTab.progress:
        return ProgressView(habitService: _habitService);
      case HabitTab.teams:
        return TeamsChallengesView(habitService: _habitService);
      case HabitTab.profile:
        return HabitProfileView(
          habitService: _habitService,
          authService: widget.authService,
        );
    }
  }

  Widget _buildMobileBottomBar() {
    return NavigationBar(
      selectedIndex: _activeTab.index,
      onDestinationSelected: (idx) {
        setState(() => _activeTab = HabitTab.values[idx]);
      },
      backgroundColor: Colors.white,
      elevation: 3,
      indicatorColor: const Color(0xFFDCFCE7),
      destinations: HabitTab.values.map((tab) {
        return NavigationDestination(
          icon: Icon(tab.icon, size: 20),
          selectedIcon: Icon(
            tab.selectedIcon,
            size: 20,
            color: const Color(0xFF16A34A),
          ),
          label: tab.title,
        );
      }).toList(),
    );
  }
}
