import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/fixed_location_banner.dart';

class _GuideSection {
  const _GuideSection({
    required this.stepNumber,
    required this.title,
    required this.summary,
    required this.steps,
    required this.icon,
    required this.color,
  });

  final String stepNumber;
  final String title;
  final String summary;
  final List<String> steps;
  final IconData icon;
  final Color color;
}

class _FaqEntry {
  const _FaqEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({
    super.key,
    required this.controller,
    required this.authController,
  });

  final CommunityController controller;
  final AuthController authController;

  static const List<_GuideSection> _guides = <_GuideSection>[
    _GuideSection(
      stepNumber: '1',
      title: 'Registration & Login',
      summary: 'Secure role-based access locked to Coimbatore-Senjerimalai.',
      steps: <String>[
        'Location is permanently set to Coimbatore-Senjerimalai — users never pick a village or community.',
        'Register with your full name, email/phone, flat or house number, and a strong password.',
        'Public registrations start with the Resident role; you can request an Owner / Coordinator upgrade for Administrator approval.',
        'Sign in anytime using your registered email or mobile number (5 failed attempts trigger a 1-minute lockout).',
      ],
      icon: Icons.login_rounded,
      color: AppTheme.royalBlue,
    ),
    _GuideSection(
      stepNumber: '2',
      title: 'Community Directory Usage',
      summary: 'Browse 30 flats, 6 rental houses, and the 22 official records safely.',
      steps: <String>[
        'Open Flats to view all 3 apartment buildings (A, B, C — 10 flats each: 19 Sold and 11 Unsold).',
        'Open Rental Building to view the separate 6 houses (R-1 to R-6: 3 Occupied and 3 Vacant).',
        'Directory defaults to the Official list (19 apartment owners + 3 rented families) without invented personal info.',
        'Personal phone numbers for owners, tenants, and residents stay hidden from regular residents. Only Administrators can add, edit, or delete records.',
      ],
      icon: Icons.contacts_rounded,
      color: Color(0xFF0F766E),
    ),
    _GuideSection(
      stepNumber: '3',
      title: 'Service Provider Calling',
      summary: '7 categories, 36 provider profiles, ratings, and verified-only calling.',
      steps: <String>[
        'Open Contacts (Call Portal) to view separate cards for Plumbing (2), Electrical (5), Water Supply (4), Cleaning (10), Security (6), Carpentry (4), and General Maintenance (5).',
        'Tap any category card to see every provider individually with star rating, availability, and contact verification status.',
        'Submit a 5-star rating and written review on any provider profile (sample ratings are clearly tagged Sample Data).',
        'Call Now stays disabled for fictional placeholders (00000 000xx) and unverified entries until an Administrator enters and verifies a real 10–13 digit number.',
      ],
      icon: Icons.call_rounded,
      color: Color(0xFFD97706),
    ),
    _GuideSection(
      stepNumber: '4',
      title: 'Complaint Submission',
      summary: 'Report community issues in seconds with priority and optional photos.',
      steps: <String>[
        'Open the Issue Portal from Home or Community & Settings.',
        'Pick one of 8 categories: Plumbing, Electrical, Water Supply, Cleaning, Security, Road, Building Maintenance, or Other.',
        'Add a clear title, detailed description, spot inside Senjerimalai, priority (Low / Medium / High / Urgent), and up to 4 optional photo attachments.',
        'Every submission generates a unique CMP-YYYY-XXXX complaint ID and immediately alerts authorized Owners / Coordinators and Administrators.',
      ],
      icon: Icons.report_problem_rounded,
      color: AppTheme.oceanBlue,
    ),
    _GuideSection(
      stepNumber: '5',
      title: 'Complaint Tracking',
      summary: 'Follow every complaint across 5 transparent stages with notifications.',
      steps: <String>[
        'Tap Track on any complaint card or open Track Complaint and enter your CMP-YYYY-XXXX ID.',
        'Residents can also pick any ticket in one tap from My Submitted Complaints.',
        'Track live progress through Submitted → Under Review → Provider Assigned → In Progress → Resolved, along with the full Status History log.',
        'Receive status-change notifications under the bell icon (My Status Updates) whenever a Coordinator/Admin updates your ticket or assigns a provider.',
      ],
      icon: Icons.track_changes_rounded,
      color: Color(0xFF6D28D9),
    ),
    _GuideSection(
      stepNumber: '6',
      title: 'Community Announcements',
      summary: 'Stay up to date with official notices published by Administrators.',
      steps: <String>[
        'Open Community Announcements from Home or Community & Settings.',
        'Filter notices across Water Interruption, Electricity Update, Cleaning Schedule, Maintenance Notice, Community Meeting, and Other Important Info.',
        'Pinned priority notices stay highlighted at the top for quick visibility.',
        'Only authorized Administrators can publish, edit, pin, or delete community announcements.',
      ],
      icon: Icons.campaign_rounded,
      color: AppTheme.verifiedGreen,
    ),
  ];

  static const List<_FaqEntry> _faqs = <_FaqEntry>[
    _FaqEntry(
      question: 'Why are resident and owner phone numbers hidden?',
      answer:
          'To protect resident privacy, personal phone numbers for apartment owners, rental families, and other residents are never displayed or callable to residents. Only verified real service provider numbers can be called from the Call Portal.',
    ),
    _FaqEntry(
      question: 'Why is Call Now disabled on some service providers?',
      answer:
          'Initial provider profiles use inactive placeholder numbers (00000 000xx). Call Now unlocks automatically once an Administrator enters and verifies a real 10–13 digit contact number.',
    ),
    _FaqEntry(
      question: 'Where do I find my Complaint ID?',
      answer:
          'After submitting an issue, the confirmation message and the issue card both show your unique CMP-YYYY-XXXX ID. You can also view all your submitted tickets inside Track Complaint.',
    ),
    _FaqEntry(
      question: 'Who can add or edit apartments, rentals, residents, or notices?',
      answer:
          'Only authorized Administrators can add, edit, or delete apartment, rental, resident, service provider, and announcement records. Owners / Coordinators can review complaints and assign service providers.',
    ),
    _FaqEntry(
      question: 'How do I reach urgent emergency help?',
      answer:
          'Tap 112 SOS on Home or open Emergency Help from Call Portal / Settings for India’s unified 112 helpline, Ambulance (108), Fire & Rescue (101), and Police (100).',
    ),
    _FaqEntry(
      question: 'Where is my data stored?',
      answer:
          'Connecta-Community currently operates offline-first and stores local records on your device using SharedPreferences. Administrators can export and import JSON backups from Community & Settings.',
    ),
  ];

  Future<void> _copyText(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('How It Works & Support')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final hPad = width >= 780 ? 24.0 : 16.0;
                final useTwoColumns = width >= 860;

                return ListView(
                  padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 36),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient(context),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x221565C0),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FixedLocationBanner(
                            compact: true,
                            onDarkBackground: true,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'How Connecta-Community Works',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'A simple guide covering registration, directory privacy, verified provider calling, complaint submission & tracking, announcements, and support.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13.5,
                              height: 1.38,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: () =>
                                    AppRoutes.openWelcomeTutorial(context),
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.royalBlue,
                                ),
                                icon: const Icon(Icons.play_circle_rounded),
                                label: const Text('Replay Welcome Tutorial'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    AppRoutes.openEmergencyHelp(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.14),
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.65),
                                  ),
                                ),
                                icon: const Icon(Icons.emergency_rounded),
                                label: const Text('Emergency 112'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Feature-by-Feature Guide',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (useTwoColumns)
                      ...List<Widget>.generate(
                        (_guides.length + 1) ~/ 2,
                        (rowIdx) {
                          final left = _guides[rowIdx * 2];
                          final rightIdx = rowIdx * 2 + 1;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _GuideCard(guide: left)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: rightIdx < _guides.length
                                      ? _GuideCard(guide: _guides[rightIdx])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    else
                      ..._guides.map(
                        (guide) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _GuideCard(guide: guide),
                        ),
                      ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Icon(
                          Icons.support_agent_rounded,
                          color: colors.primary,
                          size: 21,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Help & Support',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.cardBorderColor(context),
                        ),
                        boxShadow: AppTheme.softShadow(context),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: List<Widget>.generate(_faqs.length, (idx) {
                          final faq = _faqs[idx];
                          return Column(
                            children: [
                              if (idx > 0) const Divider(height: 1),
                              ExpansionTile(
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 2,
                                ),
                                childrenPadding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 14),
                                title: Text(
                                  faq.question,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                children: [
                                  Text(
                                    faq.answer,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.cardBorderColor(context),
                        ),
                        boxShadow: AppTheme.softShadow(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: colors.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.business_rounded,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Senjerimalai Community Office Desk',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      AppConstants.officeHours,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          _SupportRow(
                            icon: Icons.phone_rounded,
                            label: 'Office Desk (Sample)',
                            value: AppConstants.officePhone,
                            onCopy: () => _copyText(
                              context,
                              'office phone',
                              AppConstants.officePhone,
                            ),
                          ),
                          _SupportRow(
                            icon: Icons.email_rounded,
                            label: 'Office Email (Sample)',
                            value: AppConstants.officeEmail,
                            onCopy: () => _copyText(
                              context,
                              'office email',
                              AppConstants.officeEmail,
                            ),
                          ),
                          _SupportRow(
                            icon: Icons.location_on_rounded,
                            label: 'Community Address',
                            value: AppConstants.locationDetail,
                            onCopy: () => _copyText(
                              context,
                              'community address',
                              AppConstants.locationDetail,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: () => AppRoutes.openIssuePortal(
                                  context,
                                  controller: controller,
                                  authController: authController,
                                ),
                                icon: const Icon(Icons.report_problem_rounded,
                                    size: 17),
                                label: const Text('Open Issue Portal'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => AppRoutes.openTrackComplaint(
                                  context,
                                  controller: controller,
                                  authController: authController,
                                ),
                                icon: const Icon(Icons.track_changes_rounded,
                                    size: 17),
                                label: const Text('Track a Complaint'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});

  final _GuideSection guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = guide.color;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(color: color),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 15, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(guide.icon, color: color, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${guide.stepNumber}. ${guide.title}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            guide.summary,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...guide.steps.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 14,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy $label',
            visualDensity: VisualDensity.compact,
            onPressed: onCopy,
            icon: Icon(Icons.copy_rounded, size: 17, color: colors.primary),
          ),
        ],
      ),
    );
  }
}
