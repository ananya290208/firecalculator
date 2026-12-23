import 'package:flutter/material.dart';
import '../../../theme/landing_tokens.dart';

/// How It Works 3-step editorial flow for aananya.in.
class LandingHowItWorksSection extends StatelessWidget {
  final double viewportWidth;

  const LandingHowItWorksSection({
    super.key,
    required this.viewportWidth,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(viewportWidth);
    final bool isTablet = LandingTokens.isTablet(viewportWidth);
    final bool isMobile = LandingTokens.isMobile(viewportWidth);
    final double vPad = LandingTokens.sectionVerticalPadding(viewportWidth);

    const step1 = _HowItWorksStepCard(
      stepNumber: '01',
      title: 'Set your horizon & baseline',
      description:
          'Capture your mutual funds, EPF, monthly household spend in ₹, inflation assumptions, active loans, and upcoming family milestones.',
      detailBadge: 'INR · 3 / 6 / 7+ Yr Horizons',
    );

    const step2 = _HowItWorksStepCard(
      stepNumber: '02',
      title: 'Stress-test readiness & protection',
      description:
          'Check all 6 Desi Retirement dimensions—cashflow cushions, medical cover, family goals, and loan clearance—alongside your 2-step Insurance Planner.',
      detailBadge: '6-Dimension Check · Zero Guesswork',
    );

    const step3 = _HowItWorksStepCard(
      stepNumber: '03',
      title: 'Export your One-Pager Roadmap',
      description:
          'Turn your live numbers into a clear 4-phase execution plan with SIP adjustments and downloadable PDF & Excel reports across web, mobile, and desktop.',
      detailBadge: 'PDF & Excel · Calm Cadence',
    );

    return Container(
      decoration: const BoxDecoration(
        color: LandingTokens.surface,
        border: Border(
          top: BorderSide(color: LandingTokens.border, width: 1),
          bottom: BorderSide(color: LandingTokens.border, width: 1),
        ),
      ),
      child: LandingSectionContainer(
        viewportWidth: viewportWidth,
        verticalPadding: EdgeInsets.symmetric(vertical: vPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HOW IT WORKS',
              style: LandingTokens.eyebrow(),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Text(
                'A deliberate three-step workflow from baseline to execution.',
                style: LandingTokens.headlineMedium(viewportWidth),
              ),
            ),
            SizedBox(height: isMobile ? 28 : 40),
            if (isDesktop)
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: step1),
                  SizedBox(width: 24),
                  Expanded(child: step2),
                  SizedBox(width: 24),
                  Expanded(child: step3),
                ],
              )
            else if (isTablet)
              const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: step1),
                      SizedBox(width: 20),
                      Expanded(child: step2),
                    ],
                  ),
                  SizedBox(height: 20),
                  step3,
                ],
              )
            else
              const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  step1,
                  SizedBox(height: 16),
                  step2,
                  SizedBox(height: 16),
                  step3,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HowItWorksStepCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final String detailBadge;

  const _HowItWorksStepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.detailBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LandingTokens.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: LandingTokens.navyPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  stepNumber,
                  style: LandingTokens.tabularMetric(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 1,
                  color: LandingTokens.border,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: LandingTokens.titleMedium(
              color: LandingTokens.slateInk,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateSecondary,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            detailBadge,
            style: LandingTokens.tabularMetric(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: LandingTokens.tealPrimary,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
