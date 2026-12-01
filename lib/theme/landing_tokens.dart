import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Editorial design tokens & responsive layout helpers for the aananya.in landing page.
class LandingTokens {
  LandingTokens._();

  // Warm light canvas & crisp surfaces
  static const Color canvas = Color(0xFFFAF9F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF4F3EE);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderStrong = Color(0xFFCBD5E1);

  // Typography & primary ink
  static const Color navyPrimary = Color(0xFF1B365D);
  static const Color slateInk = Color(0xFF0F172A);
  static const Color slateSecondary = Color(0xFF475569);
  static const Color slateMuted = Color(0xFF64748B);

  // Strict CTA, active state, and readiness highlights
  static const Color tealPrimary = Color(0xFF0F766E);
  static const Color tealDark = Color(0xFF115E59);
  static const Color tealSoft = Color(0xFFF0FDFA);
  static const Color tealBorder = Color(0xFF99F6E4);

  static const Color emeraldReadiness = Color(0xFF166534);
  static const Color emeraldSoft = Color(0xFFF0FDF4);
  static const Color emeraldBorder = Color(0xFFBBF7D0);

  // Layout constraints & breakpoints
  static const double maxContentWidth = 1160.0;
  static const double mobileBreakpoint = 600.0;
  static const double desktopBreakpoint = 1024.0;

  static bool isMobile(double width) => width < mobileBreakpoint;
  static bool isTablet(double width) =>
      width >= mobileBreakpoint && width < desktopBreakpoint;
  static bool isDesktop(double width) => width >= desktopBreakpoint;

  /// Responsive horizontal padding: 20dp mobile, 32dp tablet, 40dp desktop.
  static double horizontalPadding(double width) {
    if (width < mobileBreakpoint) return 20.0;
    if (width < desktopBreakpoint) return 32.0;
    return 40.0;
  }

  /// Responsive vertical section spacing.
  static double sectionVerticalPadding(double width) {
    if (width < mobileBreakpoint) return 44.0;
    if (width < desktopBreakpoint) return 60.0;
    return 76.0;
  }

  // Editorial Plus Jakarta Sans typography hierarchy
  static TextStyle displayLarge(double viewportWidth, {Color? color}) {
    final double size = viewportWidth < mobileBreakpoint
        ? 32.0
        : (viewportWidth < desktopBreakpoint ? 40.0 : 48.0);
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.12,
      letterSpacing: -0.9,
      color: color ?? slateInk,
    );
  }

  static TextStyle headlineMedium(double viewportWidth, {Color? color}) {
    final double size = viewportWidth < mobileBreakpoint
        ? 24.0
        : (viewportWidth < desktopBreakpoint ? 28.0 : 32.0);
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: -0.5,
      color: color ?? slateInk,
    );
  }

  static TextStyle titleMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 18.0,
      fontWeight: fontWeight ?? FontWeight.w700,
      height: 1.35,
      letterSpacing: -0.2,
      color: color ?? slateInk,
    );
  }

  static TextStyle bodyLarge({Color? color, double? fontSize}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize ?? 16.0,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: color ?? slateSecondary,
    );
  }

  static TextStyle bodyMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 14.5,
      fontWeight: fontWeight ?? FontWeight.w400,
      height: 1.55,
      color: color ?? slateSecondary,
    );
  }

  static TextStyle eyebrow({Color? color}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
      height: 1.3,
      color: color ?? tealPrimary,
    );
  }

  static TextStyle labelMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: 13.5,
      fontWeight: fontWeight ?? FontWeight.w600,
      height: 1.35,
      color: color ?? slateInk,
    );
  }

  /// Tabular figures text style for all currency values (₹ Cr / ₹ L / ₹/mo),
  /// DRPS scores, percentages, step numbers, and streak counts.
  static TextStyle tabularMetric({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w800,
    Color? color,
    double height = 1.15,
    double letterSpacing = -0.3,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? slateInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

/// Centered maxWidth (1160dp) section container with responsive horizontal padding.
class LandingSectionContainer extends StatelessWidget {
  final Widget child;
  final double viewportWidth;
  final EdgeInsetsGeometry? verticalPadding;

  const LandingSectionContainer({
    super.key,
    required this.child,
    required this.viewportWidth,
    this.verticalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final double hPad = LandingTokens.horizontalPadding(viewportWidth);
    final EdgeInsets resolvedVertical =
        verticalPadding?.resolve(Directionality.of(context)) ?? EdgeInsets.zero;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: LandingTokens.maxContentWidth,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            hPad,
            resolvedVertical.top,
            hPad,
            resolvedVertical.bottom,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Shared editorial brand mark for aananya.in.
class AananyaBrandMark extends StatelessWidget {
  final VoidCallback? onTap;
  final bool inverted;

  const AananyaBrandMark({
    super.key,
    this.onTap,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: inverted ? LandingTokens.tealPrimary : LandingTokens.navyPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: inverted
                  ? Colors.white.withValues(alpha: 0.18)
                  : LandingTokens.navyPrimary,
              width: 1,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'a',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
              Positioned(
                right: 5,
                bottom: 5,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: inverted ? Colors.white : const Color(0xFF2DD4BF),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'aananya.in',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: inverted ? Colors.white : LandingTokens.slateInk,
          ),
        ),
      ],
    );

    if (onTap == null) return content;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: content,
      ),
    );
  }
}
