import 'package:flutter/material.dart';
import '../../services/visit_counter_service.dart';
import '../../theme/landing_tokens.dart';
import 'widgets/landing_footer_section.dart';
import 'widgets/landing_hero_section.dart';
import 'widgets/landing_how_it_works_section.dart';
import 'widgets/landing_insurance_shield_section.dart';
import 'widgets/landing_navbar.dart';
import 'widgets/landing_pillars_section.dart';

/// Refined, editorial landing page for aananya.in combining FIRE Tracker,
/// Desi Retirement (DRPS), Insurance Shield, and Habit Tracker across Web, Mobile, and Desktop.
class LandingPageScreen extends StatefulWidget {
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;
  final VoidCallback onOpenHabitTracker;
  final VoidCallback? onOpenInsuranceAdvisor;

  const LandingPageScreen({
    super.key,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
    required this.onOpenHabitTracker,
    this.onOpenInsuranceAdvisor,
  });

  @override
  State<LandingPageScreen> createState() => _LandingPageScreenState();
}

class _LandingPageScreenState extends State<LandingPageScreen> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _firePillarKey = GlobalKey();
  final GlobalKey _drpsPillarKey = GlobalKey();
  final GlobalKey _habitsPillarKey = GlobalKey();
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
                  LandingNavbar(
                    viewportWidth: viewportWidth,
                    onScrollToTop: _scrollToTop,
                    onScrollToFire: () => _scrollToSection(_firePillarKey),
                    onScrollToDrps: () => _scrollToSection(_drpsPillarKey),
                    onScrollToHabits: () => _scrollToSection(_habitsPillarKey),
                    onScrollToHowItWorks: () => _scrollToSection(_howItWorksKey),
                    onPrimaryCta: widget.onOpenFireTracker,
                    onOpenHabitsModule: widget.onOpenHabitTracker,
                  ),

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
                              onOpenHabitTracker: widget.onOpenHabitTracker,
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

                            // Three Flagship Pillars
                            LandingPillarsSection(
                              viewportWidth: viewportWidth,
                              fireKey: _firePillarKey,
                              drpsKey: _drpsPillarKey,
                              habitsKey: _habitsPillarKey,
                              onOpenFireTracker: widget.onOpenFireTracker,
                              onOpenDrpsScorecard: widget.onOpenDrpsScorecard,
                              onOpenHabitTracker: widget.onOpenHabitTracker,
                            ),

                            // Protection Layer / Insurance Shield Preview
                            LandingInsuranceShieldSection(
                              viewportWidth: viewportWidth,
                              onOpenInsuranceAdvisor:
                                  widget.onOpenInsuranceAdvisor ??
                                      widget.onOpenFireTracker,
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
                              onOpenHabitTracker: widget.onOpenHabitTracker,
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
