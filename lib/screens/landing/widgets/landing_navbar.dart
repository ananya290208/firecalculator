import 'package:flutter/material.dart';
import '../../../services/visit_counter_service.dart';
import '../../../theme/landing_tokens.dart';

/// Sticky editorial top navigation bar for aananya.in.
class LandingNavbar extends StatelessWidget {
  final double viewportWidth;
  final VoidCallback onScrollToTop;
  final VoidCallback onScrollToFire;
  final VoidCallback onScrollToDrps;
  final VoidCallback onScrollToHowItWorks;
  final VoidCallback onOpenAboutUs;
  final VoidCallback onPrimaryCta;
  final bool isLoggedIn;
  final bool isDemoMode;
  final String userName;
  final VoidCallback? onLogout;

  const LandingNavbar({
    super.key,
    required this.viewportWidth,
    required this.onScrollToTop,
    required this.onScrollToFire,
    required this.onScrollToDrps,
    required this.onScrollToHowItWorks,
    required this.onOpenAboutUs,
    required this.onPrimaryCta,
    this.isLoggedIn = false,
    this.isDemoMode = false,
    this.userName = '',
    this.onLogout,
  });

  bool get _hasActiveSession => isLoggedIn || isDemoMode;

  String get _shortDisplayName {
    if (isDemoMode) return 'Demo';
    final trimmed = userName.trim();
    if (trimmed.isEmpty) return 'Account';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = LandingTokens.isDesktop(viewportWidth);
    final bool isMobile = LandingTokens.isMobile(viewportWidth);

    return Container(
      decoration: const BoxDecoration(
        color: LandingTokens.surfaceSubtle, // Plain light-grey topbar (#E5E7EB)
        border: Border(
          bottom: BorderSide(color: LandingTokens.border, width: 1),
        ),
      ),
      child: LandingSectionContainer(
        viewportWidth: viewportWidth,
        verticalPadding: EdgeInsets.symmetric(vertical: isMobile ? 8 : 10),
        child: Row(
          children: [
            if (isDesktop)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AananyaBrandMark(onTap: onScrollToTop),
                  const SizedBox(width: 12),
                  const _TopLeftVisitPill(),
                ],
              )
            else
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AananyaBrandMark(onTap: onScrollToTop),
                        const SizedBox(width: 8),
                        const _TopLeftVisitPill(compact: true),
                      ],
                    ),
                  ),
                ),
              ),
            if (isDesktop) ...[
              const SizedBox(width: 16),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _NavSectionLink(
                          label: 'FIRE Tracker',
                          onTap: onScrollToFire,
                        ),
                        const SizedBox(width: 4),
                        _NavSectionLink(
                          label: 'Desi Retirement',
                          onTap: onScrollToDrps,
                        ),
                        const SizedBox(width: 4),
                        _NavSectionLink(
                          label: 'How It Works',
                          onTap: onScrollToHowItWorks,
                        ),
                        const SizedBox(width: 4),
                        _NavSectionLink(
                          label: 'About Us',
                          onTap: onOpenAboutUs,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              if (_hasActiveSession) ...[
                Container(
                  constraints: const BoxConstraints(maxWidth: 120),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: LandingTokens.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: LandingTokens.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: LandingTokens.navyPrimary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          _shortDisplayName,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: LandingTokens.labelMedium(
                            color: LandingTokens.slateInk,
                            fontWeight: FontWeight.w600,
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
              FilledButton(
                onPressed: onPrimaryCta,
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.navyPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Text(
                  _hasActiveSession ? 'Open App' : 'Login',
                  style: LandingTokens.labelMedium(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (_hasActiveSession && onLogout != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('landing_logout_button'),
                  onPressed: onLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LandingTokens.slateInk,
                    backgroundColor: LandingTokens.surface,
                    side: const BorderSide(color: LandingTokens.borderStrong),
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: Text(
                    isDemoMode ? 'Exit Demo' : 'Log Out',
                    style: LandingTokens.labelMedium(
                      color: LandingTokens.slateInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(width: 12),
              // Tablet & Mobile compact actions with >= 48dp tap targets
              FilledButton(
                onPressed: onPrimaryCta,
                style: FilledButton.styleFrom(
                  backgroundColor: LandingTokens.navyPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: Size(0, isMobile ? 48 : 42),
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 14 : 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: Text(
                  _hasActiveSession ? 'Open App' : 'Login',
                  style: LandingTokens.labelMedium(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!isMobile && _hasActiveSession && onLogout != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('landing_logout_button'),
                  onPressed: onLogout,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LandingTokens.slateInk,
                    backgroundColor: LandingTokens.surface,
                    side: const BorderSide(color: LandingTokens.borderStrong),
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: Text(
                    isDemoMode ? 'Exit Demo' : 'Log Out',
                    style: LandingTokens.labelMedium(
                      color: LandingTokens.slateInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              IconButton(
                key: const ValueKey('landing_mobile_menu_button'),
                tooltip: 'Navigation menu',
                onPressed: () => _showNavigationSheet(context),
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                style: IconButton.styleFrom(
                  foregroundColor: LandingTokens.slateInk,
                  backgroundColor: LandingTokens.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: const BorderSide(color: LandingTokens.borderStrong),
                  ),
                ),
                icon: const Icon(Icons.menu_rounded, size: 22),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showNavigationSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LandingTokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const AananyaBrandMark(),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: LandingTokens.slateSecondary,
                      ),
                    ),
                  ],
                ),
                const Divider(color: LandingTokens.border, height: 20),
                if (_hasActiveSession) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: LandingTokens.canvas,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: LandingTokens.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: LandingTokens.navyPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isDemoMode
                                ? 'Previewing in Demo Mode'
                                : 'Signed in as ${userName.trim().isNotEmpty ? userName.trim() : 'Account'}',
                            style: LandingTokens.labelMedium(
                              color: LandingTokens.slateInk,
                              fontWeight: FontWeight.w600,
                            ).copyWith(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                _SheetNavItem(
                  icon: Icons.trending_up_rounded,
                  label: 'FIRE Tracker',
                  subtitle: 'Retirement horizon & INR corpus simulator',
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    onScrollToFire();
                  },
                ),
                _SheetNavItem(
                  icon: Icons.verified_user_outlined,
                  label: 'Desi Retirement',
                  subtitle: '6-dimension Indian household readiness check',
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    onScrollToDrps();
                  },
                ),
                _SheetNavItem(
                  icon: Icons.route_outlined,
                  label: 'How It Works',
                  subtitle: 'Three deliberate steps from baseline to roadmap',
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    onScrollToHowItWorks();
                  },
                ),
                _SheetNavItem(
                  icon: Icons.feedback_outlined,
                  label: 'About Us & Feedback',
                  subtitle: 'Project story & share your feedback (up to 2,000 chars)',
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    onOpenAboutUs();
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    onPrimaryCta();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: LandingTokens.tealPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: Text(
                    'Open FIRE Tracker',
                    style: LandingTokens.labelMedium(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    onOpenAboutUs();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LandingTokens.navyPrimary,
                    side: const BorderSide(color: LandingTokens.borderStrong),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: Text(
                    'About Us & Feedback',
                    style: LandingTokens.labelMedium(
                      color: LandingTokens.navyPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_hasActiveSession && onLogout != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const ValueKey('landing_sheet_logout_button'),
                    onPressed: () {
                      Navigator.of(sheetCtx).pop();
                      onLogout!();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LandingTokens.slateInk,
                      side: const BorderSide(color: LandingTokens.borderStrong),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: Text(
                      isDemoMode ? 'Exit Demo Mode' : 'Log Out',
                      style: LandingTokens.labelMedium(
                        color: LandingTokens.slateInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopLeftVisitPill extends StatelessWidget {
  final bool compact;

  const _TopLeftVisitPill({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: VisitCounterService.instance,
      builder: (context, _) {
        final counter = VisitCounterService.instance;
        final text = counter.isLoaded
            ? (compact ? counter.formattedCount : counter.label)
            : '—';

        return Tooltip(
          message: 'Unique visitors on aananya.in',
          child: Container(
            key: const ValueKey('top_left_visit_counter'),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: LandingTokens.surface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: LandingTokens.border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.visibility_outlined,
                  size: 13,
                  color: LandingTokens.tealPrimary,
                ),
                const SizedBox(width: 5),
                Text(
                  text,
                  style: LandingTokens.tabularMetric(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LandingTokens.slateSecondary,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavSectionLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NavSectionLink({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: LandingTokens.slateSecondary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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

class _SheetNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetNavItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: LandingTokens.canvas,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LandingTokens.border),
                ),
                child: Icon(icon, size: 18, color: LandingTokens.navyPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: LandingTokens.labelMedium(
                        color: LandingTokens.slateInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: LandingTokens.bodyMedium(
                        color: LandingTokens.slateMuted,
                      ).copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: LandingTokens.slateMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
