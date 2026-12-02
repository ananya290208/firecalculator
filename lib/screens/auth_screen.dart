import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/landing_tokens.dart';
import '../widgets/exit_dialog.dart';

/// Unified, distraction-free Sign In & Registration screen for aananya.in.
/// Shared seamlessly across FIRE Tracker, Desi Retirement, and Habit Tracker.
class AuthScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback? onBackToLanding;
  final String? destinationLabel;

  const AuthScreen({
    super.key,
    required this.authService,
    this.onBackToLanding,
    this.destinationLabel,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = true;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _statusMessage;
  bool _isSuccessNotice = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rememberMe = widget.authService.rememberMe;
    _isLogin = true;
    if (!kIsWeb && widget.authService.userEmail.isNotEmpty) {
      _emailController.text = widget.authService.userEmail;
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
      _statusMessage = null;
      _isSuccessNotice = false;
    });

    if (!_formKey.currentState!.validate()) return;

    if (!_isLogin &&
        _passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _statusMessage = 'Passwords do not match.';
      });
      return;
    }

    setState(() => _isLoading = true);

    String? result;
    if (_isLogin) {
      result = await widget.authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    } else {
      result = await widget.authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    }

    if (mounted) {
      final bool isConfirmationNotice =
          result != null && result.toLowerCase().startsWith('account created');
      setState(() {
        _isLoading = false;
        _statusMessage = result;
        _isSuccessNotice = isConfirmationNotice;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LandingTokens.canvas,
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
            final bool isMobile = LandingTokens.isMobile(constraints.maxWidth);

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 32,
                  vertical: isMobile ? 24 : 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.onBackToLanding != null) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: widget.onBackToLanding,
                            icon: const Icon(Icons.arrow_back_rounded, size: 16),
                            label: Text(
                              'Back to aananya.in',
                              style: LandingTokens.labelMedium(
                                color: LandingTokens.navyPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: LandingTokens.navyPrimary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      _buildAuthCard(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAuthCard() {
    final destination = widget.destinationLabel;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingTokens.border, width: 1),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Unified aananya.in Brand Header
            const Center(child: AananyaBrandMark()),
            const SizedBox(height: 14),

            if (destination != null && destination.isNotEmpty) ...[
              Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: LandingTokens.tealSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: LandingTokens.tealBorder),
                  ),
                  child: Text(
                    'Continue to $destination',
                    style: LandingTokens.labelMedium(
                      color: LandingTokens.tealDark,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            Text(
              _isLogin
                  ? 'Sign in to your account'
                  : 'Create your aananya.in account',
              textAlign: TextAlign.center,
              style: LandingTokens.titleMedium(
                color: LandingTokens.slateInk,
                fontWeight: FontWeight.w800,
              ).copyWith(fontSize: 21),
            ),
            const SizedBox(height: 6),
            Text(
              'One account synced across Web, Mobile, and Desktop.',
              textAlign: TextAlign.center,
              style: LandingTokens.bodyMedium(
                color: LandingTokens.slateMuted,
              ).copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 20),

            // Segmented Sign In / Create Account Switcher
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: LandingTokens.canvas,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LandingTokens.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildModeTab(
                      label: 'Sign In',
                      selected: _isLogin,
                      onTap: () {
                        setState(() {
                          _isLogin = true;
                          _statusMessage = null;
                          _isSuccessNotice = false;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: _buildModeTab(
                      label: 'Create Account',
                      selected: !_isLogin,
                      onTap: () {
                        setState(() {
                          _isLogin = false;
                          _statusMessage = null;
                          _isSuccessNotice = false;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Status / Error / Confirmation Banner
            if (_statusMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isSuccessNotice
                      ? LandingTokens.emeraldSoft
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isSuccessNotice
                        ? LandingTokens.emeraldBorder
                        : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _isSuccessNotice
                          ? Icons.mark_email_read_outlined
                          : Icons.error_outline_rounded,
                      color: _isSuccessNotice
                          ? LandingTokens.emeraldReadiness
                          : Colors.red.shade700,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: LandingTokens.bodyMedium(
                          color: _isSuccessNotice
                              ? LandingTokens.emeraldReadiness
                              : Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Full Name (Register mode)
            if (!_isLogin) ...[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (val.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
            ],

            // Email Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.email_outlined, size: 18),
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please enter your email address';
                }
                if (!_isLogin && (!val.contains('@') || !val.contains('.'))) {
                  return 'Please enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: _isLogin ? null : 'Minimum 6 characters',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 18,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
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
            const SizedBox(height: 14),

            // Confirm Password (Register mode)
            if (!_isLogin) ...[
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      );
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
            ],

            // Remember Me
            Material(
              color: Colors.transparent,
              child: CheckboxListTile(
                value: _rememberMe,
                onChanged: (val) => setState(() => _rememberMe = val ?? true),
                title: Text(
                  'Keep me signed in on this device',
                  style: LandingTokens.bodyMedium(
                    color: LandingTokens.slateSecondary,
                    fontWeight: FontWeight.w500,
                  ).copyWith(fontSize: 13),
                ),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                visualDensity: VisualDensity.compact,
                activeColor: LandingTokens.tealPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Submit CTA (>= 48dp height)
            FilledButton(
              onPressed: _isLoading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: LandingTokens.tealPrimary,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _isLogin ? 'Sign In' : 'Create Account',
                      style: LandingTokens.labelMedium(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ).copyWith(fontSize: 14.5),
                    ),
            ),

            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Divider(color: LandingTokens.border, height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'OR',
                    style: LandingTokens.eyebrow(
                      color: LandingTokens.slateMuted,
                    ).copyWith(fontSize: 10.5),
                  ),
                ),
                const Expanded(
                  child: Divider(color: LandingTokens.border, height: 1),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Neutral Demo Mode Preview Button
            InkWell(
              key: const ValueKey('demo_calculator_button'),
              onTap: () => widget.authService.enterDemoMode(),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: LandingTokens.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LandingTokens.borderStrong),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: LandingTokens.tealSoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: LandingTokens.tealBorder),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: LandingTokens.tealPrimary,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            runSpacing: 2,
                            children: [
                              Text(
                                'Continue in Demo Mode',
                                style: LandingTokens.labelMedium(
                                  color: LandingTokens.slateInk,
                                  fontWeight: FontWeight.w700,
                                ).copyWith(fontSize: 13),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: LandingTokens.emeraldSoft,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: LandingTokens.emeraldBorder,
                                  ),
                                ),
                                child: Text(
                                  'FREE PREVIEW',
                                  style: LandingTokens.eyebrow(
                                    color: LandingTokens.emeraldReadiness,
                                  ).copyWith(fontSize: 8.5, letterSpacing: 0.6),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Explore locally without creating an account',
                            style: LandingTokens.bodyMedium(
                              color: LandingTokens.slateMuted,
                            ).copyWith(fontSize: 12),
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
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? LandingTokens.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? Border.all(color: LandingTokens.border, width: 1)
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LandingTokens.labelMedium(
            color: selected
                ? LandingTokens.navyPrimary
                : LandingTokens.slateMuted,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ).copyWith(fontSize: 13),
        ),
      ),
    );
  }
}
