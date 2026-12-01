import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/exit_dialog.dart';

class AuthScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback? onBackToLanding;

  const AuthScreen({
    super.key,
    required this.authService,
    this.onBackToLanding,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;
  String _selectedHorizon = '7 Years';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rememberMe = widget.authService.rememberMe;
    if (kIsWeb) {
      _isLogin = true;
      _emailController.text = '';
    } else {
      if (!widget.authService.isRegistered) {
        _isLogin = false;
      } else {
        _emailController.text = widget.authService.userEmail;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    if (!_isLogin) {
      if (_passwordController.text != _confirmPasswordController.text) {
        setState(() {
          _errorMessage = 'Passwords do not match.';
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    String? error;
    if (_isLogin) {
      error = await widget.authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    } else {
      error = await widget.authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
        _errorMessage = error;
      });
    }
  }

  void _fillDemoCredentials() {
    setState(() {
      _isLogin = true;
      _emailController.text = 'ananya';
      _passwordController.text = 'FireCalc@2025';
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: kIsWeb
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              actions: const [
                ExitButton(),
                SizedBox(width: 8),
              ],
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final bool isSplitScreen = width >= 960;

            if (isSplitScreen) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left 68%: Editorial Product Showcase & FIRE Insights
                  Expanded(
                    flex: 68,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(36, 28, 28, 36),
                      child: _buildShowcaseColumn(context),
                    ),
                  ),

                  // Subtle Vertical Divider
                  Container(
                    width: 1,
                    color: AppTheme.borderLight,
                  ),

                  // Right 32%: Sticky Dedicated Client Portal & Auth Sidebar
                  SizedBox(
                    width: (width * 0.32).clamp(360.0, 440.0),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 28, 36),
                      child: _buildAuthCard(context),
                    ),
                  ),
                ],
              );
            } else {
              // Mobile / Tablet View: Stacked Layout
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.onBackToLanding != null) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: widget.onBackToLanding,
                          icon: const Icon(Icons.arrow_back_rounded, size: 16),
                          label: const Text(
                            'Back to aananya.in',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.primaryNavy,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 6),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    _buildMobileHero(context),
                    const SizedBox(height: 18),
                    _buildAuthCard(context),
                    const SizedBox(height: 24),
                    _buildReadinessPreviewCard(context),
                    const SizedBox(height: 20),
                    _buildFeaturePillars(context),
                    const SizedBox(height: 24),
                    _buildFooter(context),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }

  // =========================================================================
  // LEFT SHOWCASE PORTION (Editorial, Readiness Snapshot & 6 Feature Pillars)
  // =========================================================================

  Widget _buildShowcaseColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.onBackToLanding != null) ...[
          TextButton.icon(
            onPressed: widget.onBackToLanding,
            icon: const Icon(Icons.arrow_back_rounded, size: 16),
            label: const Text(
              'Back to aananya.in',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.primaryNavy,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Top Brand Header & Cross-Platform Availability Pills
        _buildTopHeader(),
        const SizedBox(height: 20),

        // Hero Headline & Value Proposition
        _buildHeroSection(),
        const SizedBox(height: 24),

        // Illustrative FIRE Readiness Snapshot Preview Card
        _buildReadinessPreviewCard(context),
        const SizedBox(height: 24),

        // 6 Core Feature Pillars (2x3 Grid)
        _buildFeaturePillars(context),
        const SizedBox(height: 32),

        // Platform Support Footer
        _buildFooter(context),
      ],
    );
  }

  Widget _buildTopHeader() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.explore_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'FIRE Simulator',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreenLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.primaryGreen.withOpacity(0.3)),
                      ),
                      child: const Text(
                        'INR ₹',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Institutional-Grade Personal FIRE Readiness',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),

        // Platform Badges
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _buildPlatformPill('Web App'),
            _buildPlatformPill('iOS'),
            _buildPlatformPill('Android'),
            _buildPlatformPill('Windows .exe'),
          ],
        ),
      ],
    );
  }

  Widget _buildPlatformPill(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBEB),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 14, color: AppTheme.accentAmber),
              SizedBox(width: 6),
              Text(
                'Built for Indian Equity MFs, EPF, LTCG Tax & Inflation',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentAmber,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Know Your Exact FIRE Number.\nRetire Years Ahead of Schedule.',
          style: TextStyle(
            fontSize: 32,
            height: 1.18,
            fontWeight: FontWeight.w900,
            color: AppTheme.primaryNavy,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Precision wealth-readiness modeling across 3-, 6-, 7-, and 10-year horizons—combining Mutual Fund compounding, EPF growth, 6% inflation, 12.5% LTCG tax guardrails, SWP-to-SIP comparisons, loan EMI overlap protection, and real estate & gold tracking.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.5,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileHero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.savings_rounded,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            const Text(
              'FIRE Simulator (INR)',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryNavy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Know Your Exact FIRE Number. Retire Ahead of Schedule.',
          style: TextStyle(
            fontSize: 22,
            height: 1.25,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryNavy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Institutional modeling with dual MF + EPF compounding, post-retirement debt overhang, milestone sinking funds, and SWP-to-SIP simulation.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.4,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // ILLUSTRATIVE READINESS PREVIEW CARD WITH COMPOUNDING TRAJECTORY
  // =========================================================================

  Widget _buildReadinessPreviewCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Card Header Chrome
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
              border: Border(bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Sample Readiness Snapshot • 7-Year Runway',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _buildMicroBadge('12% MF CAGR', AppTheme.primaryNavy),
                    _buildMicroBadge('8.25% EPF', AppTheme.primaryGreen),
                    _buildMicroBadge('6% Inflation', AppTheme.accentAmber),
                  ],
                ),
              ],
            ),
          ),

          // Card Body: KPI Snapshot & Interactive Visual Trajectory
          Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isStacked = constraints.maxWidth < 720;

                if (isStacked) {
                  return Column(
                    children: [
                      _buildPreviewKpis(),
                      const SizedBox(height: 14),
                      _buildPreviewCurve(),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: _buildPreviewKpis()),
                    const SizedBox(width: 16),
                    Expanded(flex: 7, child: _buildPreviewCurve()),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicroBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildPreviewKpis() {
    return Column(
      children: [
        // Projected Corpus Hero Container
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryNavy,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Projected Combined Corpus',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Yr 7 Target',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6EE7B7),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                '₹10.47 Cr',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '₹9.02 Cr Equity MF + ₹1.45 Cr EPF',
                style: TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 25x Target & Surplus Container
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '25x FIRE Target (4% SWR)',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '₹9.02 Cr',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '+₹1.45 Cr Surplus',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF166534),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewCurve() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Compounding Trajectory (Yr 0 → Yr 7)',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                ),
              ),
              Text(
                '30x Benchmark: ₹10.83 Cr',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: CompoundingCurvePainter(),
            ),
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Yr 0 (₹3.90 Cr)',
                  style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
                ),
              ),
              Expanded(
                child: Text(
                  'Yr 3 (₹6.10 Cr)',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
                ),
              ),
              Expanded(
                child: Text(
                  'Yr 7 (₹10.47 Cr)',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 6 CORE FEATURE PILLARS (Representing all developed modules)
  // =========================================================================

  Widget _buildFeaturePillars(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isTwoCol = constraints.maxWidth >= 540;

        final pillars = [
          _buildPillarCard(
            icon: Icons.speed_rounded,
            color: AppTheme.primaryNavy,
            title: '25x & 30x FIRE Target Engine',
            desc:
                'Inflation-adjusted lifestyle modeling (4% & 3.33% SWR) across 3-, 6-, 7-, and 10-year horizons with instant surplus/shortfall tracking.',
          ),
          _buildPillarCard(
            icon: Icons.swap_horiz_rounded,
            color: AppTheme.primaryGreen,
            title: 'Stay-Invested vs. SWP-to-SIP Analyzer',
            desc:
                'Compare uninterrupted equity compounding against monthly SWP-to-SIP transfers and upfront 12.5% LTCG tax drag (> ₹1.25L/yr).',
          ),
          _buildPillarCard(
            icon: Icons.shield_outlined,
            color: AppTheme.primaryGreen,
            title: 'Sequence-of-Returns 3-Year Debt Bucket',
            desc:
                'Model shifting equity SIPs to 7% debt 3 years prior to retirement to build a defensive safety cushion without premature liquidation.',
          ),
          _buildPillarCard(
            icon: Icons.account_balance_outlined,
            color: AppTheme.accentAmber,
            title: 'Liabilities, Home Loans & EMI Guard',
            desc:
                'Separate lifelong lifestyle expenses from temporary home/car EMIs, calculating exact PV discounted debt overhang and SIP squeeze.',
          ),
          _buildPillarCard(
            icon: Icons.domain_rounded,
            color: AppTheme.primaryNavy,
            title: 'Net Worth & Physical Asset Tracking',
            desc:
                'Comprehensive tracking of real estate (land, flats with mortgage/rental offset), physical gold, and fixed deposits alongside equities.',
          ),
          _buildPillarCard(
            icon: Icons.celebration_outlined,
            color: AppTheme.primaryGreen,
            title: 'Major Milestone Expenses & Life Goals',
            desc:
                'Calculate required sinking-fund compounding SIPs for child education, weddings, luxury upgrades, and world travel.',
          ),
        ];

        if (isTwoCol) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: pillars[0]),
                  const SizedBox(width: 14),
                  Expanded(child: pillars[1]),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: pillars[2]),
                  const SizedBox(width: 14),
                  Expanded(child: pillars[3]),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: pillars[4]),
                  const SizedBox(width: 14),
                  Expanded(child: pillars[5]),
                ],
              ),
            ],
          );
        }

        return Column(
          children: pillars
              .map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: p,
                  ))
              .toList(),
        );
      },
    );
  }

  Widget _buildPillarCard({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: const Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          Text(
            'Seamless cloud sync across iOS, Android, Web & Windows Desktop.',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
          Text(
            'Educational tool • Not SEBI advice',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // RIGHT PORTION: DEDICATED STICKY AUTHENTICATION CARD & CLIENT PORTAL
  // =========================================================================

  Widget _buildAuthCard(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Client Portal Header with 256-bit TLS Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'CLIENT PORTAL',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 0.8,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.bgLight,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_rounded,
                          size: 10, color: AppTheme.textMuted),
                      SizedBox(width: 4),
                      Text(
                        '256-bit TLS',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            Text(
              _isLogin ? 'Welcome back' : 'Start your FIRE plan',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryNavy,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _isLogin
                  ? 'Sign in to access your saved FIRE horizons, SWP comparisons, and EMI schedules.'
                  : 'Create an account to sync your simulations across all your devices.',
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textMuted,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),

            // Segmented Toggle: Sign In / Create Account
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isLogin = true;
                          _errorMessage = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: _isLogin ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: _isLogin
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _isLogin
                                ? AppTheme.primaryNavy
                                : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isLogin = false;
                          _errorMessage = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: !_isLogin ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: !_isLogin
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: !_isLogin
                                ? AppTheme.primaryNavy
                                : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Demo Mode Action Card / Button (FREE PREVIEW)
            InkWell(
              key: const ValueKey('demo_calculator_button'),
              onTap: () {
                widget.authService.enterDemoMode();
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 2,
                            children: [
                              const Text(
                                'Demo - FIRE Calculator',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'FREE PREVIEW',
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF166534),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '1-click preview of core calculator & dashboard',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppTheme.primaryGreen,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Status / Error Alert Banner
            if (_errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Full Name (in Register mode)
            if (!_isLogin) ...[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'e.g., Rajesh Sharma',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
            ],

            // Email / Username Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'Email Address / Username',
                hintText: 'name@example.com or ananya',
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                prefixIcon: Icon(Icons.email_outlined, size: 18),
                border: OutlineInputBorder(),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter your email or username';
                }
                if (!_isLogin && (!val.contains('@') || !val.contains('.'))) {
                  return 'Please enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),

            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: _isLogin ? null : 'Min. 6 characters',
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 32, minHeight: 32),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Please enter your password';
                }
                if (!_isLogin && val.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),

            // Confirm Password Field (Register mode only)
            if (!_isLogin) ...[
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Please confirm your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // Target Horizon Selector (Register mode)
              DropdownButtonFormField<String>(
                value: _selectedHorizon,
                isExpanded: true,
                style: const TextStyle(fontSize: 12, color: AppTheme.textDark),
                decoration: const InputDecoration(
                  labelText: 'Target Horizon Runway',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  prefixIcon: Icon(Icons.flag_outlined, size: 18),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: '3 Years', child: Text('3 Years (Accelerated)')),
                  DropdownMenuItem(
                      value: '6 Years', child: Text('6 Years (Balanced)')),
                  DropdownMenuItem(
                      value: '7 Years', child: Text('7 Years (Extended)')),
                  DropdownMenuItem(
                      value: '10 Years', child: Text('10 Years (Stress Test)')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedHorizon = val);
                },
              ),
              const SizedBox(height: 10),
            ],

            // Remember Me
            Material(
              color: Colors.transparent,
              child: CheckboxListTile(
                value: _rememberMe,
                onChanged: (val) {
                  setState(() {
                    _rememberMe = val ?? true;
                  });
                },
                title: const Text(
                  'Remember me on this browser',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                visualDensity: VisualDensity.compact,
                activeColor: AppTheme.primaryNavy,
              ),
            ),
            const SizedBox(height: 6),

            // Submit Button
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _isLogin ? 'Sign In to FIRE Simulator' : 'Register & Launch Platform',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(height: 8),

            // Mode switch helper button
            Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _isLogin = !_isLogin;
                    _errorMessage = null;
                  });
                },
                child: Text(
                  _isLogin
                      ? "Don't have an account yet? Create Account"
                      : "Already have an account? Sign In",
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Demo Credentials 1-Click Helper Pill (shown in login mode)
            if (_isLogin)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.key_rounded,
                        size: 13, color: AppTheme.textMuted),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Demo: ananya / FireCalc@2025',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _fillDemoCredentials,
                      borderRadius: BorderRadius.circular(4),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          'Auto-fill',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
}

// =========================================================================
// CUSTOM PAINTER: Smooth Compounding Curve matching preview HTML
// =========================================================================

class CompoundingCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, h * 0.25), Offset(w, h * 0.25), gridPaint);
    canvas.drawLine(Offset(0, h * 0.60), Offset(w, h * 0.60), gridPaint);
    canvas.drawLine(Offset(0, h * 0.90), Offset(w, h * 0.90), gridPaint);

    // 25x Target dashed line
    final targetY = h * 0.38;
    final targetPaint = Paint()
      ..color = AppTheme.primaryNavy
      ..strokeWidth = 1.2;
    double startX = 0;
    while (startX < w) {
      canvas.drawLine(
          Offset(startX, targetY), Offset(startX + 6, targetY), targetPaint);
      startX += 10;
    }

    // Smooth Cubic Compounding Curve
    final path = Path();
    final p0 = Offset(10, h * 0.85); // Yr 0 (3.9 Cr)
    final p1 = Offset(w * 0.45, h * 0.62); // Yr 3 (6.1 Cr)
    final p2 = Offset(w - 10, h * 0.15); // Yr 7 (10.47 Cr)

    path.moveTo(p0.dx, p0.dy);
    path.cubicTo(w * 0.22, h * 0.80, w * 0.35, h * 0.64, p1.dx, p1.dy);
    path.cubicTo(w * 0.60, h * 0.52, w * 0.80, h * 0.26, p2.dx, p2.dy);

    // Area fill gradient
    final fillPath = Path.from(path)
      ..lineTo(p2.dx, h * 0.90)
      ..lineTo(p0.dx, h * 0.90)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primaryGreen.withOpacity(0.25),
          AppTheme.primaryGreen.withOpacity(0.01),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(fillPath, fillPaint);

    // Stroke line
    final strokePaint = Paint()
      ..color = AppTheme.primaryGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, strokePaint);

    // Milestone Nodes
    final dotPaint = Paint()..color = AppTheme.primaryGreen;
    final navyPaint = Paint()..color = AppTheme.primaryNavy;
    final whitePaint = Paint()..color = Colors.white;

    canvas.drawCircle(p0, 3.5, navyPaint);
    canvas.drawCircle(p1, 3.5, dotPaint);
    canvas.drawCircle(p2, 5, dotPaint);
    canvas.drawCircle(p2, 3, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
