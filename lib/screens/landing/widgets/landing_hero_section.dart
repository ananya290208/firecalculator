import 'package:flutter/material.dart';
import '../../../theme/landing_tokens.dart';

/// Hero section for aananya.in with 2-column desktop layout and visual preview card.
class LandingHeroSection extends StatelessWidget {
  final double viewportWidth;
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;

  const LandingHeroSection({
    super.key,
    required this.viewportWidth,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(viewportWidth);
    final bool isMobile = LandingTokens.isMobile(viewportWidth);
    final double vPad = isMobile ? 36.0 : (isDesktop ? 68.0 : 48.0);

    return LandingSectionContainer(
      viewportWidth: viewportWidth,
      verticalPadding: EdgeInsets.symmetric(vertical: vPad),
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 11,
                  child: _buildHeroCopy(isMobile: false),
                ),
                const SizedBox(width: 48),
                Expanded(
                  flex: 10,
                  child: LandingHeroPreviewCard(
                    onOpenFireTracker: onOpenFireTracker,
                    onOpenDrpsScorecard: onOpenDrpsScorecard,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroCopy(isMobile: isMobile),
                SizedBox(height: isMobile ? 28 : 36),
                LandingHeroPreviewCard(
                  onOpenFireTracker: onOpenFireTracker,
                  onOpenDrpsScorecard: onOpenDrpsScorecard,
                ),
              ],
            ),
    );
  }

  Widget _buildHeroCopy({required bool isMobile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Editorial Eyebrow Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: LandingTokens.tealSoft,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LandingTokens.tealBorder, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: LandingTokens.tealPrimary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'INDIAN FINANCIAL INDEPENDENCE & READINESS',
                  style: LandingTokens.eyebrow(
                    color: LandingTokens.tealDark,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Display Headline
        Text(
          'Plan financial independence.\nMeasure real readiness.',
          style: LandingTokens.displayLarge(viewportWidth),
        ),
        const SizedBox(height: 18),

        // Subcopy (1.6 line height)
        Text(
          'aananya.in brings together Indian FIRE corpus modeling, a 6-dimension Desi Retirement check, a 2-step Insurance Planner, and downloadable One-Pager Roadmaps—built around INR household realities.',
          style: LandingTokens.bodyLarge(
            fontSize: isMobile ? 15.5 : 17.0,
            color: LandingTokens.slateSecondary,
          ),
        ),
        const SizedBox(height: 28),

        // Primary & Secondary CTAs (>= 48dp tap targets, full-width on mobile)
        if (isMobile) ...[
          FilledButton.icon(
            onPressed: onOpenFireTracker,
            style: FilledButton.styleFrom(
              backgroundColor: LandingTokens.tealPrimary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 50),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            iconAlignment: IconAlignment.end,
            label: Text(
              'Open FIRE Tracker',
              style: LandingTokens.labelMedium(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 14.5),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onOpenDrpsScorecard,
            style: OutlinedButton.styleFrom(
              foregroundColor: LandingTokens.navyPrimary,
              backgroundColor: LandingTokens.surface,
              side: const BorderSide(color: LandingTokens.borderStrong),
              minimumSize: const Size(double.infinity, 50),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Check Desi Retirement',
              style: LandingTokens.labelMedium(
                color: LandingTokens.navyPrimary,
                fontWeight: FontWeight.w700,
              ).copyWith(fontSize: 14.5),
            ),
          ),
        ] else ...[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: onOpenFireTracker,
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.tealPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                iconAlignment: IconAlignment.end,
                label: Text(
                  'Open FIRE Tracker',
                  style: LandingTokens.labelMedium(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 14.5),
                ),
              ),
              OutlinedButton(
                onPressed: onOpenDrpsScorecard,
                style: OutlinedButton.styleFrom(
                  foregroundColor: LandingTokens.navyPrimary,
                  backgroundColor: LandingTokens.surface,
                  side: const BorderSide(color: LandingTokens.borderStrong),
                  minimumSize: const Size(0, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Check Desi Retirement',
                  style: LandingTokens.labelMedium(
                    color: LandingTokens.navyPrimary,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 14.5),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 26),

        // Subtle Proof / Architecture Strip
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: const [
            _HeroMetaItem(
              icon: Icons.currency_rupee_rounded,
              text: 'INR Native (₹ Cr / ₹ L)',
            ),
            _HeroMetaItem(
              icon: Icons.shield_outlined,
              text: '6-Dimension Desi Retirement',
            ),
            _HeroMetaItem(
              icon: Icons.lock_outline_rounded,
              text: 'Local-First Privacy',
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroMetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroMetaItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: LandingTokens.tealPrimary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateMuted,
              fontWeight: FontWeight.w600,
            ).copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}

/// Editorial visual preview card illustrating FIRE corpus readiness,
/// Desi Retirement index, and protection readiness with tabular numerals.
class LandingHeroPreviewCard extends StatelessWidget {
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;

  const LandingHeroPreviewCard({
    super.key,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Card Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HOUSEHOLD READINESS SNAPSHOT',
                      style: LandingTokens.eyebrow(
                        color: LandingTokens.slateMuted,
                      ).copyWith(fontSize: 10.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '6-Year Horizon · INR Baseline',
                      style: LandingTokens.labelMedium(
                        color: LandingTokens.navyPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: LandingTokens.emeraldSoft,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: LandingTokens.emeraldBorder,
                    width: 1,
                  ),
                ),
                child: Text(
                  'On Track',
                  style: LandingTokens.labelMedium(
                    color: LandingTokens.emeraldReadiness,
                    fontWeight: FontWeight.w700,
                  ).copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 1. FIRE Corpus Readiness Block
          InkWell(
            onTap: onOpenFireTracker,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LandingTokens.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LandingTokens.border, width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Projected FIRE Corpus',
                          style: LandingTokens.labelMedium(
                            color: LandingTokens.slateSecondary,
                          ).copyWith(fontSize: 12.5),
                        ),
                      ),
                      Text(
                        '3.33% SWR · 30x Target',
                        style: LandingTokens.tabularMetric(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: LandingTokens.tealPrimary,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '₹8.42 Cr',
                            style: LandingTokens.tabularMetric(
                              fontSize: 30,
                              color: LandingTokens.navyPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Spend ₹1.25 L/mo',
                          style: LandingTokens.tabularMetric(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: LandingTokens.slateSecondary,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Clean hairline progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      value: 0.91,
                      minHeight: 7,
                      backgroundColor: LandingTokens.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        LandingTokens.tealPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'MF + EPF Dual Compounding',
                          style: LandingTokens.bodyMedium(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '91.4% of ₹9.21 Cr',
                        style: LandingTokens.tabularMetric(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LandingTokens.emeraldReadiness,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Two-column bottom metrics: DRPS Score & Habit Consistency
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DRPS Readiness Mini Card
              Expanded(
                child: InkWell(
                  onTap: onOpenDrpsScorecard,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LandingTokens.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LandingTokens.border, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DESI RETIREMENT',
                          style: LandingTokens.eyebrow(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '86',
                                style: LandingTokens.tabularMetric(
                                  fontSize: 26,
                                  color: LandingTokens.emeraldReadiness,
                                ),
                              ),
                              Text(
                                ' / 100',
                                style: LandingTokens.tabularMetric(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: LandingTokens.slateMuted,
                                  letterSpacing: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Independence Ready',
                          style: LandingTokens.labelMedium(
                            color: LandingTokens.slateInk,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '6 household dimensions checked',
                          style: LandingTokens.bodyMedium(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Insurance & One-Pager Roadmap Mini Card
              Expanded(
                child: InkWell(
                  onTap: onOpenFireTracker,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LandingTokens.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LandingTokens.border, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ONE-PAGER ROADMAP',
                          style: LandingTokens.eyebrow(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '4',
                                style: LandingTokens.tabularMetric(
                                  fontSize: 26,
                                  color: LandingTokens.navyPrimary,
                                ),
                              ),
                              Text(
                                ' phases ready',
                                style: LandingTokens.tabularMetric(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: LandingTokens.slateMuted,
                                  letterSpacing: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'PDF & Excel Export',
                          style: LandingTokens.labelMedium(
                            color: LandingTokens.slateInk,
                            fontWeight: FontWeight.w700,
                          ).copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Goals, SIP & cover gaps',
                          style: LandingTokens.bodyMedium(
                            color: LandingTokens.slateMuted,
                          ).copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
