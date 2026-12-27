import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/visit_counter_service.dart';
import '../../theme/landing_tokens.dart';
import 'widgets/landing_footer_section.dart';
import 'widgets/landing_hero_section.dart';
import 'widgets/landing_how_it_works_section.dart';
import 'widgets/landing_navbar.dart';
import 'widgets/landing_pillars_section.dart';

/// Refined, editorial landing page for aananya.in combining FIRE Tracker
/// and Desi Retirement across Web, Mobile, and Desktop.
class LandingPageScreen extends StatefulWidget {
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;
  final VoidCallback? onOpenHabitTracker;
  final VoidCallback? onOpenAboutUs;
  final AuthService? authService;

  const LandingPageScreen({
    super.key,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
    this.onOpenHabitTracker,
    this.onOpenAboutUs,
    this.authService,
  });

  @override
  State<LandingPageScreen> createState() => _LandingPageScreenState();
}

class _LandingPageScreenState extends State<LandingPageScreen> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _firePillarKey = GlobalKey();
  final GlobalKey _drpsPillarKey = GlobalKey();
  final GlobalKey _howItWorksKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    VisitCounterService.instance.recordVisitIfNeeded();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  void _handleLogout(BuildContext context) {
    final auth = widget.authService;
    if (auth == null) return;
    if (auth.isDemoMode) {
      auth.exitDemoMode();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: LandingTokens.navyPrimary, size: 20),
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
              backgroundColor: LandingTokens.navyPrimary,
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

  Widget _buildNavbar(BuildContext context, double viewportWidth) {
    final auth = widget.authService;
    if (auth == null) {
      return LandingNavbar(
        viewportWidth: viewportWidth,
        onScrollToTop: _scrollToTop,
        onScrollToFire: () => _scrollToSection(_firePillarKey),
        onScrollToDrps: () => _scrollToSection(_drpsPillarKey),
        onScrollToHowItWorks: () => _scrollToSection(_howItWorksKey),
        onOpenAboutUs: widget.onOpenAboutUs ?? _scrollToTop,
        onPrimaryCta: widget.onOpenFireTracker,
      );
    }

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        return LandingNavbar(
          viewportWidth: viewportWidth,
          onScrollToTop: _scrollToTop,
          onScrollToFire: () => _scrollToSection(_firePillarKey),
          onScrollToDrps: () => _scrollToSection(_drpsPillarKey),
          onScrollToHowItWorks: () => _scrollToSection(_howItWorksKey),
          onOpenAboutUs: widget.onOpenAboutUs ?? _scrollToTop,
          onPrimaryCta: widget.onOpenFireTracker,
          isLoggedIn: auth.isLoggedIn,
          isDemoMode: auth.isDemoMode,
          userName: auth.userName,
          onLogout: () => _handleLogout(context),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final clampedMedia = MediaQuery.of(context).copyWith(
      textScaler: MediaQuery.textScalerOf(context).clamp(
        minScaleFactor: 0.85,
        maxScaleFactor: 1.2,
      ),
    );

    return MediaQuery(
      data: clampedMedia,
      child: Scaffold(
        backgroundColor: LandingTokens.canvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double viewportWidth = constraints.maxWidth;

              return Column(
                children: [
                  // 1. Sticky Top Navigation Bar
                  _buildNavbar(context, viewportWidth),

                  // 2. Scrollable Editorial Body wrapped in SelectionArea for Web
                  Expanded(
                    child: SelectionArea(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Hero Section
                            LandingHeroSection(
                              viewportWidth: viewportWidth,
                              onOpenFireTracker: widget.onOpenFireTracker,
                              onOpenDrpsScorecard: widget.onOpenDrpsScorecard,
                            ),

                            // Subtle section hairline divider
                            LandingSectionContainer(
                              viewportWidth: viewportWidth,
                              child: const Divider(
                                color: LandingTokens.border,
                                height: 1,
                              ),
                            ),

                            // Two Flagship Pillars (FIRE Tracker & Desi Retirement)
                            LandingPillarsSection(
                              viewportWidth: viewportWidth,
                              fireKey: _firePillarKey,
                              drpsKey: _drpsPillarKey,
                              onOpenFireTracker: widget.onOpenFireTracker,
                              onOpenDrpsScorecard: widget.onOpenDrpsScorecard,
                            ),

                            // How It Works (3-Step Flow)
                            KeyedSubtree(
                              key: _howItWorksKey,
                              child: LandingHowItWorksSection(
                                viewportWidth: viewportWidth,
                              ),
                            ),

                            // Closing CTA Banner & Footer
                            LandingFooterSection(
                              viewportWidth: viewportWidth,
                              onOpenFireTracker: widget.onOpenFireTracker,
                              onOpenDrpsScorecard: widget.onOpenDrpsScorecard,
                              onOpenAboutUs:
                                  widget.onOpenAboutUs ?? _scrollToTop,
                              onScrollToHowItWorks: () =>
                                  _scrollToSection(_howItWorksKey),
                              onScrollToTop: _scrollToTop,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
