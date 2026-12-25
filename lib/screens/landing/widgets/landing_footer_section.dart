import 'package:flutter/material.dart';
import '../../../theme/landing_tokens.dart';

/// Closing CTA banner and clean aligned footer for aananya.in.
class LandingFooterSection extends StatelessWidget {
  final double viewportWidth;
  final VoidCallback onOpenFireTracker;
  final VoidCallback onOpenDrpsScorecard;
  final VoidCallback onOpenAboutUs;
  final VoidCallback onScrollToHowItWorks;
  final VoidCallback onScrollToTop;

  const LandingFooterSection({
    super.key,
    required this.viewportWidth,
    required this.onOpenFireTracker,
    required this.onOpenDrpsScorecard,
    required this.onOpenAboutUs,
    required this.onScrollToHowItWorks,
    required this.onScrollToTop,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(viewportWidth);
    final bool isMobile = LandingTokens.isMobile(viewportWidth);
    final double vPad = LandingTokens.sectionVerticalPadding(viewportWidth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Plain Grey Project Callout Panel (matching Question Paper Allocation aesthetic)
        LandingSectionContainer(
          viewportWidth: viewportWidth,
          verticalPadding: EdgeInsets.symmetric(vertical: vPad),
          child: Container(
            padding: EdgeInsets.all(isMobile ? 18 : (isDesktop ? 28 : 24)),
            decoration: BoxDecoration(
              color: LandingTokens.surfaceSubtle,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: LandingTokens.border,
                width: 1,
              ),
            ),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _buildCtaCopy(),
                      ),
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.end,
                              children: _buildCtaButtons(isMobile: false),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCtaCopy(),
                      const SizedBox(height: 24),
                      if (isMobile) ...[
                        _buildCtaButtons(isMobile: true)[0],
                        const SizedBox(height: 12),
                        _buildCtaButtons(isMobile: true)[1],
                      ] else
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: _buildCtaButtons(isMobile: false),
                        ),
                    ],
                  ),
          ),
        ),

        // 2. Clean Editorial Footer
        Container(
          decoration: const BoxDecoration(
            color: LandingTokens.canvas,
            border: Border(
              top: BorderSide(color: LandingTokens.border, width: 1),
            ),
          ),
          child: LandingSectionContainer(
            viewportWidth: viewportWidth,
            verticalPadding: EdgeInsets.symmetric(
              vertical: isMobile ? 28 : 36,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AananyaBrandMark(onTap: onScrollToTop),
                      const SizedBox(height: 10),
                      Text(
                        'Personal independence, Desi retirement readiness, and practical Indian wealth planning.',
                        style: LandingTokens.bodyMedium(
                          color: LandingTokens.slateMuted,
                        ).copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        children: _buildFooterLinks(),
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AananyaBrandMark(onTap: onScrollToTop),
                            const SizedBox(height: 10),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: Text(
                                'Personal independence, Desi retirement readiness, and practical Indian wealth planning.',
                                style: LandingTokens.bodyMedium(
                                  color: LandingTokens.slateMuted,
                                ).copyWith(fontSize: 13.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 6,
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 6,
                            children: _buildFooterLinks(),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                const Divider(color: LandingTokens.border, height: 1),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '© 2026 aananya.in · Built for Indian household financial independence',
                      style: LandingTokens.bodyMedium(
                        color: LandingTokens.slateMuted,
                      ).copyWith(fontSize: 12.5),
                    ),
                    Text(
                      'Web · iOS · Android · Desktop',
                      style: LandingTokens.labelMedium(
                        color: LandingTokens.slateMuted,
                        fontWeight: FontWeight.w600,
                      ).copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: LandingTokens.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: LandingTokens.border, width: 1),
                  ),
                  child: Text(
                    'Disclaimer: This is my study project while I am graduating in Data Science.',
                    style: LandingTokens.bodyMedium(
                      color: LandingTokens.slateMuted,
                    ).copyWith(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCtaCopy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GET STARTED',
          style: LandingTokens.eyebrow(
            color: LandingTokens.slateSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Bring clarity to your corpus, goals, and protection plan.',
          style: LandingTokens.headlineMedium(
            viewportWidth,
            color: LandingTokens.slateInk,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Run your Indian FIRE numbers, check your 100-point Desi Retirement index, and download your One-Pager Roadmap—all in one place.',
          style: LandingTokens.bodyLarge(
            color: LandingTokens.slateSecondary,
            fontSize: 14.5,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCtaButtons({required bool isMobile}) {
    return [
      FilledButton.icon(
        onPressed: onOpenFireTracker,
        style: FilledButton.styleFrom(
          backgroundColor: LandingTokens.navyPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: Size(isMobile ? double.infinity : 0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        icon: const Icon(Icons.arrow_forward_rounded, size: 17),
        iconAlignment: IconAlignment.end,
        label: Text(
          'Launch FIRE Tracker',
          style: LandingTokens.labelMedium(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ).copyWith(fontSize: 14),
        ),
      ),
      OutlinedButton(
        onPressed: onOpenAboutUs,
        style: OutlinedButton.styleFrom(
          foregroundColor: LandingTokens.slateInk,
          backgroundColor: LandingTokens.surface,
          side: const BorderSide(
            color: LandingTokens.borderStrong,
            width: 1,
          ),
          minimumSize: Size(isMobile ? double.infinity : 0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        child: Text(
          'Share Feedback',
          style: LandingTokens.labelMedium(
            color: LandingTokens.slateInk,
            fontWeight: FontWeight.w600,
          ).copyWith(fontSize: 14),
        ),
      ),
    ];
  }

  List<Widget> _buildFooterLinks() {
    return [
      _FooterLink(label: 'FIRE Tracker', onTap: onOpenFireTracker),
      _FooterLink(label: 'Desi Retirement', onTap: onOpenDrpsScorecard),
      _FooterLink(label: 'How It Works', onTap: onScrollToHowItWorks),
      _FooterLink(label: 'About Us & Feedback', onTap: onOpenAboutUs),
    ];
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: LandingTokens.slateSecondary,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: Text(
        label,
        style: LandingTokens.labelMedium(
          color: LandingTokens.slateSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
