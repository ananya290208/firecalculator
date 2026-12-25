import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clean, utilitarian grey design tokens inspired by the Question Paper
/// Allocation project — straightforward college Data Science project aesthetic.
class LandingTokens {
  LandingTokens._();

  // Neutral grey canvas, plain topbar, and crisp bordered panels
  static const Color canvas = Color(0xFFF4F4F5); // Zinc 100
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFE5E7EB); // Plain light grey bar
  static const Color border = Color(0xFFD4D4D8); // 1px neutral grey border
  static const Color borderStrong = Color(0xFFA1A1AA); // Input & button border

  // Typography & charcoal ink
  static const Color navyPrimary = Color(0xFF334155); // Primary slate-grey button/header
  static const Color slateInk = Color(0xFF27272A); // Primary charcoal text
  static const Color slateSecondary = Color(0xFF52525B); // Secondary grey text
  static const Color slateMuted = Color(0xFF71717A); // Muted metadata text

  // Restrained neutral-grey accents (no flashy SaaS teal/cyan)
  static const Color tealPrimary = Color(0xFF334155);
  static const Color tealDark = Color(0xFF1E293B);
  static const Color tealSoft = Color(0xFFE5E7EB);
  static const Color tealBorder = Color(0xFFD4D4D8);

  // Subtle status colors kept only for actual financial pass/surplus states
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

  /// Responsive horizontal padding: 16dp mobile, 24dp tablet, 32dp desktop.
  static double horizontalPadding(double width) {
    if (width < mobileBreakpoint) return 16.0;
    if (width < desktopBreakpoint) return 24.0;
    return 32.0;
  }

  /// Compact, practical vertical section spacing.
  static double sectionVerticalPadding(double width) {
    if (width < mobileBreakpoint) return 28.0;
    if (width < desktopBreakpoint) return 36.0;
    return 44.0;
  }

  // Straightforward Inter sans-serif typography
  static TextStyle displayLarge(double viewportWidth, {Color? color}) {
    final double size = viewportWidth < mobileBreakpoint
        ? 26.0
        : (viewportWidth < desktopBreakpoint ? 30.0 : 34.0);
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: -0.3,
      color: color ?? slateInk,
    );
  }

  static TextStyle headlineMedium(double viewportWidth, {Color? color}) {
    final double size = viewportWidth < mobileBreakpoint
        ? 20.0
        : (viewportWidth < desktopBreakpoint ? 22.0 : 24.0);
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.25,
      letterSpacing: -0.2,
      color: color ?? slateInk,
    );
  }

  static TextStyle titleMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.inter(
      fontSize: 16.0,
      fontWeight: fontWeight ?? FontWeight.w700,
      height: 1.35,
      letterSpacing: 0.0,
      color: color ?? slateInk,
    );
  }

  static TextStyle bodyLarge({Color? color, double? fontSize}) {
    return GoogleFonts.inter(
      fontSize: fontSize ?? 14.5,
      fontWeight: FontWeight.w400,
      height: 1.55,
      color: color ?? slateSecondary,
    );
  }

  static TextStyle bodyMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.inter(
      fontSize: 13.5,
      fontWeight: fontWeight ?? FontWeight.w400,
      height: 1.5,
      color: color ?? slateSecondary,
    );
  }

  static TextStyle eyebrow({Color? color}) {
    return GoogleFonts.inter(
      fontSize: 11.0,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      height: 1.3,
      color: color ?? slateSecondary,
    );
  }

  static TextStyle labelMedium({Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.inter(
      fontSize: 13.0,
      fontWeight: fontWeight ?? FontWeight.w600,
      height: 1.35,
      color: color ?? slateInk,
    );
  }

  /// Tabular figures text style for all currency values (₹ Cr / ₹ L / ₹/mo),
  /// readiness scores, percentages, and step numbers.
  static TextStyle tabularMetric({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double height = 1.15,
    double letterSpacing = 0.0,
  }) {
    return GoogleFonts.inter(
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

/// Plain, clean brand mark for aananya.in (no flashy accent dots).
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
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: inverted ? Colors.white : LandingTokens.navyPrimary,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: inverted ? LandingTokens.border : LandingTokens.tealDark,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            'A',
            style: GoogleFonts.inter(
              color: inverted ? LandingTokens.slateInk : Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'aananya.in',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: inverted ? Colors.white : LandingTokens.slateInk,
          ),
        ),
      ],
    );

    if (onTap == null) return content;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: content,
      ),
    );
  }
}
