import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../controllers/fire_calculator_controller.dart';
import '../services/auth_service.dart';
import '../services/visit_counter_service.dart';
import '../theme/app_theme.dart';
import 'about_us_screen.dart';
import 'auth_screen.dart';
import 'landing/landing_page_screen.dart';
import 'main_navigation_screen.dart';
import 'mf_compare_screen.dart';
import 'patent_filing_screen.dart';

enum WebsiteTab {
  home,
  fireCalculator,
  mfCompare,
  habitTracker,
  financialPlanning,
  patentFiling,
  aboutUs,
}

extension WebsiteTabDetails on WebsiteTab {
  /// Whether this tab is visible in the top banner navigation
  bool get isVisible {
    switch (this) {
      case WebsiteTab.home:
      case WebsiteTab.habitTracker:
      case WebsiteTab.patentFiling:
        return false; // Home via brand mark/button; Habit Tracker disabled for now
      default:
        return true;
    }
  }

  String get title {
    switch (this) {
      case WebsiteTab.home:
        return 'Home';
      case WebsiteTab.fireCalculator:
        return 'FIRE Calculator';
      case WebsiteTab.mfCompare:
        return 'MF Compare';
      case WebsiteTab.habitTracker:
        return 'Good Habits';
      case WebsiteTab.financialPlanning:
        return 'Financial Planning';
      case WebsiteTab.patentFiling:
        return 'Patent Filing';
      case WebsiteTab.aboutUs:
        return 'About Us';
    }
  }

  IconData get icon {
    switch (this) {
      case WebsiteTab.home:
        return Icons.home_outlined;
      case WebsiteTab.fireCalculator:
        return Icons.calculate_rounded;
      case WebsiteTab.mfCompare:
        return Icons.compare_arrows_rounded;
      case WebsiteTab.habitTracker:
        return Icons.spa_rounded;
      case WebsiteTab.financialPlanning:
        return Icons.trending_up_rounded;
      case WebsiteTab.patentFiling:
        return Icons.verified_rounded;
      case WebsiteTab.aboutUs:
        return Icons.info_outline_rounded;
    }
  }

  String get description {
    switch (this) {
      case WebsiteTab.home:
        return 'aananya.in personal independence, Desi retirement readiness, and daily habit execution platform.';
      case WebsiteTab.fireCalculator:
        return 'Institutional financial independence and early retirement simulator for Indian HNIs and professionals.';
      case WebsiteTab.mfCompare:
        return 'Compare Indian mutual fund portfolios side by side for common equity holdings, overlap %, and scrip uniqueness (mfcompare.aananya.in).';
      case WebsiteTab.habitTracker:
        return 'Calm, distraction-free habit tracker and team accountability platform for running, walking, gym, yoga, reading, and custom routines.';
      case WebsiteTab.financialPlanning:
        return 'Comprehensive cashflow projections, multi-goal wealth allocation, estate planning, and tax optimization.';
      case WebsiteTab.patentFiling:
        return 'End-to-end intellectual property protection, automated provisional drafting, prior art search, and portfolio docketing.';
      case WebsiteTab.aboutUs:
        return 'Learn about Ananya’s mission, technological architecture, engineering principles, and wealth advisory framework.';
    }
  }

  List<String> get upcomingFeatures {
    switch (this) {
      case WebsiteTab.home:
      case WebsiteTab.fireCalculator:
      case WebsiteTab.mfCompare:
      case WebsiteTab.habitTracker:
        return [];
      case WebsiteTab.financialPlanning:
        return [
          'Dynamic multi-scenario cashflow & liquidity stress testing',
          'Tax-efficient asset location & harvesting strategies',
          'Automated rebalancing thresholds across equities and fixed income',
          'Custom estate distribution & trust modeling',
        ];
      case WebsiteTab.patentFiling:
        return [
          'AI-assisted provisional patent specification drafting',
          'Automated global prior art & citation search engine',
          'Indian Patent Office (IPO) & PCT filing status docketing',
          'IP portfolio valuation and annuity renewal tracker',
        ];
      case WebsiteTab.aboutUs:
        return [
          'Founding story & executive team credentials',
          'Core investment philosophy & mathematical models',
          'Security, privacy, and local-first data architecture',
          'Client advisory services & institutional partnerships',
        ];
    }
  }
}

class WebsiteShell extends StatefulWidget {
  final FireCalculatorController controller;
  final AuthService? authService;
  final WebsiteTab? initialTab;

  const WebsiteShell({
    super.key,
    required this.controller,
    this.authService,
    this.initialTab,
  });

  @override
  State<WebsiteShell> createState() => _WebsiteShellState();
}

class _WebsiteShellState extends State<WebsiteShell> {
  late WebsiteTab _activeTab;
  int _fireInitialTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab ?? WebsiteTab.home;
    if (widget.initialTab == null) {
      _checkInitialRoute();
    }
  }

  void _checkInitialRoute() {
    if (!kIsWeb) return;
    try {
      final uri = Uri.base;
      final host = uri.host.toLowerCase();
      final path = uri.path.toLowerCase();
      final fragment = uri.fragment.toLowerCase();
      final queryParam = uri.queryParameters['tab']?.toLowerCase() ??
          uri.queryParameters['module']?.toLowerCase() ??
          '';

      if (host.contains('mfcompare') ||
          path.contains('mfcompare') ||
          path.contains('mf-compare') ||
          fragment.contains('mfcompare') ||
          fragment.contains('mf-compare') ||
          queryParam == 'mfcompare' ||
          queryParam == 'mf-compare') {
        _activeTab = WebsiteTab.mfCompare;
      } else if (path.contains('about') ||
          path.contains('feedback') ||
          fragment.contains('about') ||
          fragment.contains('feedback') ||
          queryParam == 'about' ||
          queryParam == 'feedback') {
        _activeTab = WebsiteTab.aboutUs;
      } else if (path.contains('insurance') ||
          fragment.contains('insurance') ||
          queryParam == 'insurance') {
        _activeTab = WebsiteTab.fireCalculator;
        _fireInitialTabIndex = 6;
      } else if (path.contains('drps') ||
          fragment.contains('drps') ||
          queryParam == 'drps') {
        _activeTab = WebsiteTab.fireCalculator;
        _fireInitialTabIndex = 7;
      } else if (path.contains('fire') ||
          path.contains('calculator') ||
          queryParam == 'fire' ||
          queryParam == 'calculator') {
        _activeTab = WebsiteTab.fireCalculator;
        _fireInitialTabIndex = 0;
      }
    } catch (_) {}
  }

  void _openFireModule({int initialIndex = 0}) {
    setState(() {
      _fireInitialTabIndex = initialIndex;
      _activeTab = WebsiteTab.fireCalculator;
    });
  }

  void _onTabSelected(WebsiteTab tab) {
    if (tab == WebsiteTab.home ||
        tab == WebsiteTab.fireCalculator ||
        tab == WebsiteTab.mfCompare ||
        tab == WebsiteTab.aboutUs) {
      setState(() {
        if (tab == WebsiteTab.fireCalculator) {
          _fireInitialTabIndex = 0;
        }
        _activeTab = tab;
      });
      return;
    }

    setState(() {
      _activeTab = tab;
    });

    // Prompt requested: "On clicking other tags it should popup under construction."
    _showUnderConstructionDialog(context, tab);
  }

  void _showUnderConstructionDialog(BuildContext context, WebsiteTab tab) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.construction_rounded,
                color: Color(0xFFD97706),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Under Construction',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  Text(
                    tab.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'The ${tab.title} module is currently under active construction and will launch in an upcoming release.',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textDark,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.bgLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PLANNED CAPABILITIES',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...tab.upcomingFeatures.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 14,
                            color: AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              f,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textDark,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Stay on this Page',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryNavy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.calculate_rounded, size: 16),
            label: const Text(
              'Back to FIRE Calculator',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _activeTab = WebsiteTab.fireCalculator;
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dedicated editorial landing page renders with its own sticky top bar
    if (_activeTab == WebsiteTab.home) {
      return LandingPageScreen(
        authService: widget.authService,
        onOpenFireTracker: () => _openFireModule(initialIndex: 0),
        onOpenDrpsScorecard: () => _openFireModule(initialIndex: 7),
        onOpenAboutUs: () => _onTabSelected(WebsiteTab.aboutUs),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBanner(context),
            Expanded(
              child: _buildActiveTabContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    final auth = widget.authService;
    Widget buildBannerBody() {
      return LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final bool isCompact = width < 920;

          return Container(
            decoration: const BoxDecoration(
              color: AppTheme.navyLight, // #E5E7EB plain light-grey topbar
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.borderLight, // #D4D4D8
                  width: 1,
                ),
              ),
            ),
            child: isCompact
                ? _buildCompactBanner(context)
                : _buildDesktopBanner(context),
          );
        },
      );
    }

    if (auth == null) return buildBannerBody();

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => buildBannerBody(),
    );
  }

  Widget _buildDesktopBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // Brand Logo & Title
          _buildBrandHeader(),
          const SizedBox(width: 16),
          // Navigation Tabs (never overflows horizontally)
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: false,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: WebsiteTab.values
                    .where((tab) => tab.isVisible)
                    .map((tab) => _buildTabItem(tab))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _buildAccountBannerControls(context, compact: false),
          _buildBackToLandingButton(),
        ],
      ),
    );
  }

  Widget _buildCompactBanner(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _buildBrandHeader(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildAccountBannerControls(context, compact: true),
              _buildBackToLandingButton(compact: true),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: WebsiteTab.values
                .where((tab) => tab.isVisible)
                .map((tab) => _buildTabItem(tab))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountBannerControls(
    BuildContext context, {
    required bool compact,
  }) {
    final auth = widget.authService;
    if (auth == null || (!auth.isLoggedIn && !auth.isDemoMode)) {
      return const SizedBox.shrink();
    }

    if (auth.isDemoMode) {
      return Padding(
        padding: EdgeInsets.only(right: compact ? 6 : 8),
        child: FilledButton(
          key: const ValueKey('portal_signin_button'),
          onPressed: () => auth.exitDemoMode(),
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(0, 34),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: 6,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: const Text(
            'Sign In',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    final trimmedName = auth.userName.trim();
    final shortName = trimmedName.isNotEmpty
        ? trimmedName.split(RegExp(r'\s+')).first
        : 'Account';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact) ...[
          Container(
            constraints: const BoxConstraints(maxWidth: 130),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 13,
                  color: AppTheme.primaryNavy,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    shortName,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
        OutlinedButton.icon(
          key: const ValueKey('portal_logout_button'),
          onPressed: () => _confirmPortalLogout(context, auth),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.textDark,
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFA1A1AA), width: 1),
            minimumSize: const Size(0, 34),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: 6,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          icon: const Icon(Icons.logout_rounded, size: 13),
          label: const Text(
            'Log Out',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ),
        SizedBox(width: compact ? 6 : 8),
      ],
    );
  }

  void _confirmPortalLogout(BuildContext context, AuthService auth) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppTheme.primaryNavy, size: 20),
            SizedBox(width: 8),
            Text('Log Out'),
          ],
        ),
        content: Text(
          'Log out of "${auth.userName.isNotEmpty ? auth.userName : auth.userEmail}" on this browser?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryNavy,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  Widget _buildBackToLandingButton({bool compact = false}) {
    return OutlinedButton.icon(
      key: const ValueKey('back_to_landing_button'),
      onPressed: () => _onTabSelected(WebsiteTab.home),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.textDark,
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFFA1A1AA), width: 1),
        minimumSize: Size(0, compact ? 34 : 34),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: 6,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      icon: const Icon(Icons.arrow_back_rounded, size: 14),
      label: const Text(
        'Home',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return InkWell(
      onTap: () => _onTabSelected(WebsiteTab.home),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: const Text(
                'A',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              "Ananya's",
              style: TextStyle(
                color: AppTheme.textDark,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: const Text(
                'PORTAL',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ListenableBuilder(
              listenable: VisitCounterService.instance,
              builder: (context, _) {
                final counter = VisitCounterService.instance;
                if (!counter.isLoaded) return const SizedBox.shrink();
                return Tooltip(
                  message: 'Unique visitors on aananya.in',
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.visibility_outlined,
                          size: 11,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          counter.formattedCount,
                          style: const TextStyle(
                            color: AppTheme.textDark,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(WebsiteTab tab) {
    final bool isSelected = _activeTab == tab;

    return InkWell(
      onTap: () => _onTabSelected(tab),
      borderRadius: BorderRadius.circular(3),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(
            color: isSelected ? AppTheme.borderLight : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              tab.icon,
              size: 14,
              color: isSelected ? AppTheme.primaryNavy : AppTheme.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              tab.title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppTheme.textDark : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    switch (_activeTab) {
      case WebsiteTab.home:
      case WebsiteTab.habitTracker:
        return LandingPageScreen(
          authService: widget.authService,
          onOpenFireTracker: () => _openFireModule(initialIndex: 0),
          onOpenDrpsScorecard: () => _openFireModule(initialIndex: 7),
          onOpenAboutUs: () => _onTabSelected(WebsiteTab.aboutUs),
        );
      case WebsiteTab.fireCalculator:
        return _buildFireCalculatorContent();
      case WebsiteTab.mfCompare:
        return const MfCompareScreen();
      case WebsiteTab.aboutUs:
        return AboutUsScreen(
          authService: widget.authService,
          onOpenFireTracker: () => _openFireModule(initialIndex: 0),
        );
      case WebsiteTab.patentFiling:
        return PatentFilingScreen(
          onNavigateToCalculator: () => _onTabSelected(WebsiteTab.fireCalculator),
        );
      case WebsiteTab.financialPlanning:
        return _buildUnderConstructionContent(_activeTab);
    }
  }

  Widget _buildFireCalculatorContent() {
    final effectiveAuth = widget.authService;
    final String destinationLabel =
        _fireInitialTabIndex == 7 ? 'Desi Retirement' : 'FIRE Tracker';

    if (effectiveAuth != null) {
      return ListenableBuilder(
        listenable: effectiveAuth,
        builder: (context, _) {
          return (effectiveAuth.isLoggedIn || effectiveAuth.isDemoMode)
              ? MainNavigationScreen(
                  controller: widget.controller,
                  authService: effectiveAuth,
                  initialIndex: _fireInitialTabIndex,
                )
              : AuthScreen(
                  authService: effectiveAuth,
                  destinationLabel: destinationLabel,
                  onBackToLanding: () => _onTabSelected(WebsiteTab.home),
                );
        },
      );
    }

    return MainNavigationScreen(
      controller: widget.controller,
      initialIndex: _fireInitialTabIndex,
    );
  }

  Widget _buildUnderConstructionContent(WebsiteTab tab) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 680),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.construction_rounded,
                      color: Color(0xFFD97706),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'MODULE IN DEVELOPMENT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFB45309),
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tab.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                tab.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'WHAT IS COMING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryNavy,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              ...tab.upcomingFeatures.map(
                (feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreenLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          feature,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textDark,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryNavy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.calculate_rounded, size: 18),
                    label: const Text(
                      'Return to FIRE Calculator',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _activeTab = WebsiteTab.fireCalculator;
                      });
                    },
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textDark,
                      side: const BorderSide(color: AppTheme.borderLight),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text(
                      'Check Status',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      _showUnderConstructionDialog(context, tab);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
