import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/feedback_service.dart';
import '../theme/landing_tokens.dart';

/// Editorial About Us & Feedback page for aananya.in.
/// Includes Name, Email ID, and a max-2000-character feedback form.
class AboutUsScreen extends StatefulWidget {
  final AuthService? authService;
  final VoidCallback? onOpenFireTracker;

  const AboutUsScreen({
    super.key,
    this.authService,
    this.onOpenFireTracker,
  });

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackService = FeedbackService();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final TextEditingController _messageController = TextEditingController();

  bool _isSubmitting = false;
  FeedbackEntry? _submittedEntry;
  String? _errorBanner;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.authService?.userName ?? '',
    );
    _emailController = TextEditingController(
      text: widget.authService?.userEmail ?? '',
    );
    _messageController.addListener(_onMessageChanged);
  }

  void _onMessageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _messageController.removeListener(_onMessageChanged);
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorBanner = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);
    final result = await _feedbackService.submitFeedback(
      name: _nameController.text,
      email: _emailController.text,
      message: _messageController.text,
    );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (result.success) {
        _submittedEntry = result.entry;
        _messageController.clear();
      } else {
        _errorBanner = result.error ?? 'Could not submit feedback.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LandingTokens.canvas,
      body: SafeArea(
        child: SelectionArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final bool isDesktop = width >= 960;
              final bool isMobile = width < 600;
              final double hPad = isMobile ? 16 : 28;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1160),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildAboutCard(isMobile: false),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 6,
                                child: _buildFeedbackCard(isMobile: false),
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildAboutCard(isMobile: isMobile),
                              const SizedBox(height: 20),
                              _buildFeedbackCard(isMobile: isMobile),
                            ],
                          ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAboutCard({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ABOUT AANANYA.IN',
            style: LandingTokens.eyebrow(color: LandingTokens.tealPrimary),
          ),
          const SizedBox(height: 10),
          Text(
            'Built for clear Indian retirement & household wealth planning.',
            style: LandingTokens.headlineMedium(
              isMobile ? 390 : 1024,
              color: LandingTokens.navyPrimary,
            ).copyWith(fontSize: isMobile ? 22 : 26),
          ),
          const SizedBox(height: 14),
          Text(
            'aananya.in brings together Indian FIRE corpus modeling, a 6-dimension Desi Retirement Readiness Index, a focused 2-step Insurance Planner, and downloadable One-Pager Roadmaps—designed around real Indian household numbers in ₹ Lakhs and ₹ Crores.',
            style: LandingTokens.bodyLarge(
              color: LandingTokens.slateSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: LandingTokens.border, height: 1),
          const SizedBox(height: 18),
          _aboutBullet(
            Icons.currency_rupee_rounded,
            'INR-Native Compounding',
            'Models Mutual Fund SIPs, EPF growth, inflation-adjusted expenses, active loans, and life milestones together.',
          ),
          const SizedBox(height: 14),
          _aboutBullet(
            Icons.verified_user_outlined,
            'Holistic Desi Retirement Check',
            'Scores readiness across corpus depth, cashflow runway, medical protection, debt freedom, longevity, and legacy paperwork.',
          ),
          const SizedBox(height: 14),
          _aboutBullet(
            Icons.description_outlined,
            'Actionable One-Pager Roadmap',
            'Translates live projections into a downloadable PDF & Excel summary with SIP adjustments and cover shortfalls.',
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LandingTokens.canvas,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: LandingTokens.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.school_outlined,
                    size: 18,
                    color: LandingTokens.tealPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Disclaimer: This is my study project while I am graduating in Data Science. All calculations are educational simulations and not regulated investment or insurance advice.',
                    style: LandingTokens.bodyMedium(
                      color: LandingTokens.slateMuted,
                    ).copyWith(fontSize: 12.5, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          if (widget.onOpenFireTracker != null) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: widget.onOpenFireTracker,
              style: OutlinedButton.styleFrom(
                foregroundColor: LandingTokens.navyPrimary,
                side: const BorderSide(color: LandingTokens.borderStrong),
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: Text(
                'Open FIRE Calculator',
                style: LandingTokens.labelMedium(
                  color: LandingTokens.navyPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _aboutBullet(IconData icon, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: LandingTokens.tealSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: LandingTokens.tealBorder),
          ),
          child: Icon(icon, size: 17, color: LandingTokens.tealPrimary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: LandingTokens.labelMedium(
                  color: LandingTokens.navyPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: LandingTokens.bodyMedium(
                  color: LandingTokens.slateSecondary,
                ).copyWith(fontSize: 13, height: 1.45),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackCard({required bool isMobile}) {
    final int charCount = _messageController.text.length;
    final bool nearLimit = charCount >= 1800;

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: BoxDecoration(
        color: LandingTokens.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'SHARE FEEDBACK',
            style: LandingTokens.eyebrow(color: LandingTokens.tealPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'We would love to hear your suggestions',
            style: LandingTokens.titleMedium(
              color: LandingTokens.navyPrimary,
              fontWeight: FontWeight.w800,
            ).copyWith(fontSize: isMobile ? 19 : 22),
          ),
          const SizedBox(height: 6),
          Text(
            'Spotted a bug, have a feature idea, or want to suggest an improvement to the FIRE or Desi Retirement models? Drop a quick note below (up to 2,000 characters).',
            style: LandingTokens.bodyMedium(
              color: LandingTokens.slateSecondary,
            ).copyWith(fontSize: 13.5, height: 1.45),
          ),
          const SizedBox(height: 20),

          if (_submittedEntry != null) ...[
            Container(
              key: const ValueKey('feedback_success_banner'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LandingTokens.emeraldSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LandingTokens.emeraldBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: LandingTokens.emeraldReadiness,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Thank you, ${_submittedEntry!.name}!',
                          style: LandingTokens.labelMedium(
                            color: LandingTokens.emeraldReadiness,
                            fontWeight: FontWeight.w800,
                          ).copyWith(fontSize: 14.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your feedback has been recorded for ${_submittedEntry!.email}.',
                    style: LandingTokens.bodyMedium(
                      color: LandingTokens.slateInk,
                    ).copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => setState(() => _submittedEntry = null),
                    icon: const Icon(Icons.edit_note_rounded, size: 17),
                    label: const Text('Send another message'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          if (_errorBanner != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Text(
                _errorBanner!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFB91C1C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Your Name',
                  style: LandingTokens.labelMedium(
                    color: LandingTokens.navyPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: const ValueKey('feedback_name_field'),
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'Enter your full name',
                    icon: Icons.person_outline_rounded,
                  ),
                  validator: FeedbackService.validateName,
                ),
                const SizedBox(height: 14),

                Text(
                  'Email ID',
                  style: LandingTokens.labelMedium(
                    color: LandingTokens.navyPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: const ValueKey('feedback_email_field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'you@example.com',
                    icon: Icons.email_outlined,
                  ),
                  validator: FeedbackService.validateEmail,
                ),
                const SizedBox(height: 14),

                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Feedback / Message',
                      style: LandingTokens.labelMedium(
                        color: LandingTokens.navyPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$charCount / ${FeedbackService.maxMessageLength} chars',
                      key: const ValueKey('feedback_char_counter'),
                      style: LandingTokens.tabularMetric(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: nearLimit
                            ? const Color(0xFFB45309)
                            : LandingTokens.slateMuted,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: const ValueKey('feedback_message_field'),
                  controller: _messageController,
                  minLines: 5,
                  maxLines: 9,
                  maxLength: FeedbackService.maxMessageLength,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(
                      FeedbackService.maxMessageLength,
                    ),
                  ],
                  decoration: _inputDecoration(
                    hint:
                        'Share your thoughts, feature requests, or issues (max 2,000 characters)...',
                  ).copyWith(counterText: ''),
                  validator: FeedbackService.validateMessage,
                ),
                const SizedBox(height: 18),

                FilledButton.icon(
                  key: const ValueKey('feedback_submit_button'),
                  onPressed: _isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: LandingTokens.tealPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 17),
                  label: Text(
                    _isSubmitting ? 'Submitting...' : 'Submit Feedback',
                    style: LandingTokens.labelMedium(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ).copyWith(fontSize: 14.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: LandingTokens.slateMuted, fontSize: 13.5),
      prefixIcon: icon != null
          ? Icon(icon, size: 18, color: LandingTokens.slateMuted)
          : null,
      filled: true,
      fillColor: LandingTokens.canvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: LandingTokens.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: LandingTokens.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: LandingTokens.tealPrimary,
          width: 1.5,
        ),
      ),
    );
  }
}
