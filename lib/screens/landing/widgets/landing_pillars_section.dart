import 'package:flutter/material.dart';
import '../../../theme/landing_tokens.dart';

/// Three Flagship Pillars section:
/// 1. FIRE Tracker
/// 2. Desi Retirement (DRPS)
/// 3. Habit Tracker
class LandingPillarsSection extends StatelessWidget {
  final double viewportWidth;
  final GlobalKey fireKey;
  final GlobalKey drpsKey;
  final GlobalKey habitsKey;
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;
  final VoidCallback onOpenHabitTracker;

  const LandingPillarsSection({
    super.key,
    required this.viewportWidth,
    required this.fireKey,
    required this.drpsKey,
    required this.habitsKey,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
    required this.onOpenHabitTracker,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(viewportWidth);
    final bool isTablet = LandingTokens.isTablet(viewportWidth);
    final bool isMobile = LandingTokens.isMobile(viewportWidth);
    final double vPad = LandingTokens.sectionVerticalPadding(viewportWidth);

    final fireCard = _PillarCard(
      key: fireKey,
      badgeLabel: '01 · WEALTH MODELING',
      metricPill: '25x / 30x SWR',
      icon: Icons.show_chart_rounded,
      title: 'FIRE Tracker',
      description:
          'Model retirement timelines, inflation-adjusted expenses, corpus growth, and target milestones with clarity.',
      highlights: const [
        'Dual MF & EPF monthly compounding in ₹ Cr / ₹ L',
        'SWP vs SIP and Debt/Arbitrage safety-bucket stress tests',
        'Post-retirement EMI overhangs & milestone sinking funds',
      ],
      ctaLabel: 'Open FIRE Tracker',
      isFullWidthButton: isMobile,
      onPressed: onOpenFireTracker,
    );

    final drpsCard = _PillarCard(
      key: drpsKey,
      badgeLabel: '02 · INDIAN REALITIES',
      metricPill: '100-Pt Audit',
      icon: Icons.verified_user_outlined,
      title: 'Desi Retirement (DRPS)',
      description:
          'Evaluate holistic retirement readiness tailored to Indian household realities—accounting for withdrawal sustainability, liquidity buffers, healthcare defense, family obligations, longevity, and estate hygiene.',
      highlights: const [
        '6-pillar weighted readiness scorecard with live action items',
        'Base + super top-up healthcare & senior parent risk ring-fencing',
        'Net unencumbered corpus after family goals & debt PV',
      ],
      ctaLabel: 'Run DRPS Scorecard',
      isFullWidthButton: isMobile,
      onPressed: onOpenDrpsScorecard,
    );

    final habitCard = _PillarCard(
      key: habitsKey,
      badgeLabel: '03 · DAILY EXECUTION',
      metricPill: '12-Wk Rhythm',
      icon: Icons.spa_outlined,
      title: 'Habit Tracker',
      description:
          'Build daily consistency, track streaks, and turn long-term financial and personal goals into repeatable daily routines.',
      highlights: const [
        'Distraction-free Zen Mode with focus countdown timer',
        '12-week consistency heatmap & gentle "never miss twice" nudges',
        'Shared accountability teams & group challenges across aananya.in',
      ],
      ctaLabel: 'Launch Habit Tracker',
      isFullWidthButton: isMobile,
      onPressed: onOpenHabitTracker,
    );

    return LandingSectionContainer(
      viewportWidth: viewportWidth,
      verticalPadding: EdgeInsets.symmetric(vertical: vPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'THREE FLAGSHIP PILLARS',
            style: LandingTokens.eyebrow(),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              'Built as one system for Indian financial independence and daily discipline.',
              style: LandingTokens.headlineMedium(viewportWidth),
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              'Every pillar shares a unified profile and crisp INR-first architecture—eliminating scattered spreadsheets and noisy dashboards.',
              style: LandingTokens.bodyLarge(
                fontSize: isMobile ? 15 : 16,
              ),
            ),
          ),
          SizedBox(height: isMobile ? 28 : 40),

          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: fireCard),
                const SizedBox(width: 24),
                Expanded(child: drpsCard),
                const SizedBox(width: 24),
                Expanded(child: habitCard),
              ],
            )
          else if (isTablet)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: fireCard),
                    const SizedBox(width: 20),
                    Expanded(child: drpsCard),
                  ],
                ),
                const SizedBox(height: 20),
                habitCard,
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                fireCard,
                const SizedBox(height: 16),
                drpsCard,
                const SizedBox(height: 16),
                habitCard,
              ],
            ),
        ],
      ),
    );
  }
}

class _PillarCard extends StatelessWidget {
  final String badgeLabel;
  final String metricPill;
  final IconData icon;
  final String title;
  final String description;
  final List<String> highlights;
  final String ctaLabel;
  final bool isFullWidthButton;
  final VoidCallback onPressed;

  const _PillarCard({
    super.key,
    required this.badgeLabel,
    required this.metricPill,
    required this.icon,
    required this.title,
    required this.description,
    required this.highlights,
    required this.ctaLabel,
    required this.isFullWidthButton,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon + Metric Pill Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: LandingTokens.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LandingTokens.border, width: 1),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: LandingTokens.navyPrimary,
                ),
              ),
              const Spacer(),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: LandingTokens.tealSoft,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: LandingTokens.tealBorder, width: 1),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      metricPill,
                      style: LandingTokens.tabularMetric(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: LandingTokens.tealDark,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text(
            badgeLabel,
            style: LandingTokens.tabularMetric(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: LandingTokens.slateMuted,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 6),

          Text(
            title,
            style: LandingTokens.titleMedium(
              color: LandingTokens.slateInk,
              fontWeight: FontWeight.w800,
            ).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 10),

          Text(
            description,
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateSecondary,
            ),
          ),
          const SizedBox(height: 18),

          const Divider(color: LandingTokens.border, height: 1),
          const SizedBox(height: 16),

          ...highlights.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: LandingTokens.emeraldReadiness,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: LandingTokens.bodyMedium(
                        color: LandingTokens.slateInk,
                      ).copyWith(fontSize: 13.5, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Action CTA (>= 48dp tap target)
          OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: LandingTokens.tealPrimary,
              backgroundColor: LandingTokens.surface,
              side: const BorderSide(color: LandingTokens.borderStrong),
              minimumSize: Size(isFullWidthButton ? double.infinity : 0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            iconAlignment: IconAlignment.end,
            label: Text(
              ctaLabel,
              style: LandingTokens.labelMedium(
                color: LandingTokens.navyPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
