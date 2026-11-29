import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';

class PatentFilingScreen extends StatefulWidget {
  final VoidCallback onNavigateToCalculator;

  const PatentFilingScreen({
    super.key,
    required this.onNavigateToCalculator,
  });

  @override
  State<PatentFilingScreen> createState() => _PatentFilingScreenState();
}

class _PatentFilingScreenState extends State<PatentFilingScreen> {
  // Fee Calculator State
  bool _isNaturalPersonOrStartup = true; // Natural person / Startup / MSME gets ~80% discount
  bool _includeEarlyPublication = false; // Form 9
  bool _includeRequestForExamination = true; // Form 18
  int _extraPages = 0; // Pages beyond 30
  int _extraClaims = 0; // Claims beyond 10

  // Filter state for Active Docket
  String _selectedDocketFilter = 'ALL';

  // Calculate official statutory IPO fees (e-filing mode)
  double get _form1FilingFee => _isNaturalPersonOrStartup ? 1600.0 : 8000.0;
  double get _form9EarlyPubFee =>
      _includeEarlyPublication ? (_isNaturalPersonOrStartup ? 2500.0 : 12500.0) : 0.0;
  double get _form18ExamFee =>
      _includeRequestForExamination ? (_isNaturalPersonOrStartup ? 4000.0 : 20000.0) : 0.0;
  double get _extraPagesFee =>
      _extraPages * (_isNaturalPersonOrStartup ? 160.0 : 800.0);
  double get _extraClaimsFee =>
      _extraClaims * (_isNaturalPersonOrStartup ? 320.0 : 1600.0);

  double get _totalStatutoryFee =>
      _form1FilingFee +
      _form9EarlyPubFee +
      _form18ExamFee +
      _extraPagesFee +
      _extraClaimsFee;

  void _showConsultationDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final inventorCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.mark_email_read_rounded, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text('Request Patent Review', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Submit your invention title for preliminary prior art assessment & provisional drafting review.',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Invention Title / Field',
                hintText: 'e.g., Adaptive Wealth Allocation Engine',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: inventorCtrl,
              decoration: const InputDecoration(
                labelText: 'Lead Inventor / Applicant Name',
                hintText: 'e.g., Ananya',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryNavy),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invention inquiry recorded. Our patent attorney will review prior art clearance.'),
                  backgroundColor: AppTheme.primaryGreen,
                ),
              );
            },
            child: const Text('Submit for Review'),
          ),
        ],
      ),
    );
  }

  void _showChecklistDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Row(
          children: [
            Icon(Icons.checklist_rounded, color: AppTheme.primaryNavy),
            SizedBox(width: 8),
            Text('Patent Filing Checklist (IPO & PCT)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildChecklistItem('1. Form 1 (Application for Grant of Patent)', 'Signed by all inventors and applicants.'),
                _buildChecklistItem('2. Form 2 (Provisional or Complete Specification)', 'Includes description, claims (complete only), and drawings.'),
                _buildChecklistItem('3. Form 3 (Statement & Undertaking under Sec 8)', 'Details corresponding foreign applications and updates.'),
                _buildChecklistItem('4. Form 5 (Declaration as to Inventorship)', 'Filed with complete specification within 1 month.'),
                _buildChecklistItem('5. Form 18 / 18A (Request for Examination)', 'Filed within 48 months from priority/filing date.'),
                _buildChecklistItem('6. Form 26 (Power of Attorney)', 'Required if filed through a Registered Patent Agent.'),
                _buildChecklistItem('7. Priority Document & English Translation', 'Mandatory for Convention & PCT National Phase filings.'),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryNavy),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  static Widget _buildChecklistItem(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: AppTheme.primaryGreen, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: AppTheme.textDark)),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hero Header
                _buildHeroHeader(),
                const SizedBox(height: 16),

                // 2. Patent Prosecution Lifecycle (5 Stages)
                _buildLifecycleRoadmap(),
                const SizedBox(height: 16),

                // 3. Official Statutory IPO Fee Calculator
                _buildStatutoryFeeCalculator(),
                const SizedBox(height: 16),

                // 4. Demonstration IP Docket Portfolio
                _buildActiveDocketPortfolio(),
                const SizedBox(height: 16),

                // 5. Patent Drafting Review & Requirements
                _buildDraftingReviewSection(),
                const SizedBox(height: 20),

                // 6. Footer Navigation
                _buildFooterNavigation(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryNavy,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'INTELLECTUAL PROPERTY & PROSECUTION',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.8,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Patent Filing & IP Docketing Suite',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.workspace_premium_rounded, size: 14, color: AppTheme.primaryGreen),
                        SizedBox(width: 6),
                        Text(
                          'IPO / PCT REVIEW ACTIVE',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryNavy,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    icon: const Icon(Icons.calculate_rounded, size: 14),
                    label: const Text('Back to FIRE Calculator', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    onPressed: widget.onNavigateToCalculator,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFF1E293B)),
          const SizedBox(height: 10),
          const Text(
            'Institutional patent prosecution framework for Indian Patents Act (1970) and Patent Cooperation Treaty (PCT). '
            'Draft provisional specifications, track 12-month priority deadlines, verify Section 3 patentability exclusions, and compute statutory IPO fees.',
            style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildLifecycleRoadmap() {
    final stages = [
      {
        'step': 'STAGE 1',
        'title': 'Invention Disclosure & Novelty',
        'desc': 'Prior art patentability search across IPO, USPTO & EPO. Verification of Section 2(1)(j) novelty and Sec 3 non-patentable subject matter.',
        'badge': 'Novelty Clearance',
      },
      {
        'step': 'STAGE 2',
        'title': 'Provisional Filing (Form 2)',
        'desc': 'Secures earliest priority date at minimal statutory fees without formal claims. Anchors global 12-month priority clock.',
        'badge': 'Form 1 + Form 2',
      },
      {
        'step': 'STAGE 3',
        'title': 'Complete Specification',
        'desc': 'Filed within 12 months with claims tree, drawings, and best mode of operation. Extends priority into PCT international phase.',
        'badge': '12-Month Limit',
      },
      {
        'step': 'STAGE 4',
        'title': 'Publication & Examination',
        'desc': 'Statutory publication at 18 months (or Form 9 early pub). Form 18 request for substantive examination & FER response filing.',
        'badge': 'Form 9 & Form 18',
      },
      {
        'step': 'STAGE 5',
        'title': 'Grant & Annuity Maintenance',
        'desc': 'Issuance of official Letters Patent certificate. 20-year monopoly term protected with automated annual renewal annuity docketing.',
        'badge': '20-Year Term',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. END-TO-END PATENT FILING & PROSECUTION LIFECYCLE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Five critical milestones from invention conception to patent grant under Indian Patents Act & PCT.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 900;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: stages.map((s) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.bgLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryNavy,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                s['step']!,
                                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s['title']!,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s['desc']!,
                              style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted, height: 1.35),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGreenLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                s['badge']!,
                                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppTheme.primaryGreen),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }

              // Stacked for narrower viewports
              return Column(
                children: stages.map((s) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryNavy,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            s['step']!,
                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s['title']!, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppTheme.textDark)),
                              const SizedBox(height: 4),
                              Text(s['desc']!, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatutoryFeeCalculator() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '2. OFFICIAL STATUTORY IPO FILING FEE CALCULATOR',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'First Schedule of Indian Patent Rules (2003 as amended). Computes official e-filing statutory costs.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreenLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Total: ${CurrencyFormatter.formatINR(_totalStatutoryFee)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryGreen),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Entity Selector: max 2 controls per row
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 700;

              final entityWidget = Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Applicant Legal Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primaryNavy)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Natural Person / Startup / MSME', style: TextStyle(fontSize: 11)),
                            selected: _isNaturalPersonOrStartup,
                            onSelected: (val) {
                              if (val) setState(() => _isNaturalPersonOrStartup = true);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ChoiceChip(
                            label: const Text('Large Entity / Other', style: TextStyle(fontSize: 11)),
                            selected: !_isNaturalPersonOrStartup,
                            onSelected: (val) {
                              if (val) setState(() => _isNaturalPersonOrStartup = false);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              final optionsWidget = Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Official Requests & Forms', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.primaryNavy)),
                    const SizedBox(height: 4),
                    Material(
                      color: Colors.transparent,
                      child: CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Form 18: Request for Examination', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                        subtitle: Text(_isNaturalPersonOrStartup ? '₹4,000 statutory' : '₹20,000 statutory', style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                        value: _includeRequestForExamination,
                        onChanged: (val) => setState(() => _includeRequestForExamination = val ?? true),
                      ),
                    ),
                    Material(
                      color: Colors.transparent,
                      child: CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Form 9: Request for Early Publication', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                        subtitle: Text(_isNaturalPersonOrStartup ? '₹2,500 statutory' : '₹12,500 statutory', style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                        value: _includeEarlyPublication,
                        onChanged: (val) => setState(() => _includeEarlyPublication = val ?? false),
                      ),
                    ),
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: entityWidget),
                    const SizedBox(width: 12),
                    Expanded(child: optionsWidget),
                  ],
                );
              }

              return Column(
                children: [
                  entityWidget,
                  const SizedBox(height: 10),
                  optionsWidget,
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // Extra Surcharges (pages & claims)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 20,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Extra Pages (>30):', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _extraPages,
                      isDense: true,
                      items: [0, 5, 10, 20, 30, 50].map((val) {
                        return DropdownMenuItem<int>(
                          value: val,
                          child: Text('$val pages (+${CurrencyFormatter.formatINR(val * (_isNaturalPersonOrStartup ? 160.0 : 800.0))})', style: const TextStyle(fontSize: 11)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _extraPages = val ?? 0),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Extra Claims (>10):', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _extraClaims,
                      isDense: true,
                      items: [0, 2, 5, 10, 15, 20].map((val) {
                        return DropdownMenuItem<int>(
                          value: val,
                          child: Text('$val claims (+${CurrencyFormatter.formatINR(val * (_isNaturalPersonOrStartup ? 320.0 : 1600.0))})', style: const TextStyle(fontSize: 11)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _extraClaims = val ?? 0),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDocketPortfolio() {
    final dockets = [
      {
        'appNo': '202611004128',
        'title': 'Adaptive Capital Preservation & Dynamic SWP Sequence-of-Returns Protection System',
        'jurisdiction': 'Indian Patent Office (IPO - Delhi)',
        'type': 'COMPLETE SPECIFICATION',
        'status': 'FER Response Filed',
        'statusColor': const Color(0xFF047857),
        'priorityDate': '18 Feb 2025',
        'filingDate': '12 Jan 2026',
        'deadline': 'Hearing / Grant Review (Aug 2026)',
      },
      {
        'appNo': '202611009845',
        'title': 'Algorithmic Real-Time Multi-Asset Liquidity Bucket Sizing for Post-Retirement Autonomy',
        'jurisdiction': 'Indian Patent Office (IPO - Mumbai)',
        'type': 'PROVISIONAL SPECIFICATION',
        'status': 'Priority Anchored',
        'statusColor': const Color(0xFF1D4ED8),
        'priorityDate': '05 Oct 2025',
        'filingDate': '05 Oct 2025',
        'deadline': 'Complete Filing Due (05 Oct 2026)',
      },
      {
        'appNo': 'PCT/IB2026/054110',
        'title': 'Cryptographic Sovereign Net Worth Aggregation & Local-First Verification Apparatus',
        'jurisdiction': 'International Bureau (WIPO - Geneva)',
        'type': 'PCT INTERNATIONAL PHASE',
        'status': 'ISR Favorable',
        'statusColor': const Color(0xFF6D28D9),
        'priorityDate': '15 May 2025',
        'filingDate': '10 Apr 2026',
        'deadline': 'National Phase 31M Entry (Dec 2027)',
      },
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3. DEMONSTRATION IP DOCKET & PROSECUTION TRACKER',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Real-time docketing of patent applications, statutory deadlines, and examination status.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  side: const BorderSide(color: AppTheme.borderLight),
                ),
                icon: const Icon(Icons.checklist_rounded, size: 14),
                label: const Text('Filing Checklist', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                onPressed: () => _showChecklistDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            children: dockets.map((d) {
              final color = d['statusColor'] as Color;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryNavy,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                d['appNo'] as String,
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              d['jurisdiction'] as String,
                              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            d['status'] as String,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d['title'] as String,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        Text('Priority: ${d['priorityDate']}', style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                        Text('Filing: ${d['filingDate']}', style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted)),
                        Text('Next Action: ${d['deadline']}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDraftingReviewSection() {
    final criteria = [
      {'title': 'Section 2(1)(j) Novelty', 'desc': 'Invention must not be anticipated by publication in any document anywhere in the world prior to filing.'},
      {'title': 'Inventive Step (Non-Obviousness)', 'desc': 'Must feature technical advance or economic significance beyond a person skilled in the art.'},
      {'title': 'Section 3 Exclusions', 'desc': 'Verify invention does not fall under business methods, computer programs per se, or algorithms (Sec 3(k)).'},
      {'title': 'Best Mode of Operation', 'desc': 'Complete specification must fully and particularly describe the invention and its operation.'},
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '4. STATUTORY DRAFTING & PATENTABILITY REVIEW STANDARDS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Core patentability thresholds mandated by the Controller General of Patents, Designs & Trade Marks (CGPDTM).',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isWide = constraints.maxWidth >= 700;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildCriterionCard(criteria[0]['title']!, criteria[0]['desc']!),
                          const SizedBox(height: 8),
                          _buildCriterionCard(criteria[1]['title']!, criteria[1]['desc']!),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          _buildCriterionCard(criteria[2]['title']!, criteria[2]['desc']!),
                          const SizedBox(height: 8),
                          _buildCriterionCard(criteria[3]['title']!, criteria[3]['desc']!),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: criteria.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _buildCriterionCard(c['title']!, c['desc']!),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCriterionCard(String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, size: 16, color: AppTheme.primaryNavy),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textDark)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterNavigation() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.calculate_rounded, size: 18),
          label: const Text('Back to FIRE Calculator', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          onPressed: widget.onNavigateToCalculator,
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          icon: const Icon(Icons.mark_email_read_rounded, size: 16),
          label: const Text('Request Patent Review Consultation', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          onPressed: () => _showConsultationDialog(context),
        ),
      ],
    );
  }
}
