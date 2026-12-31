import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/fixed_location_banner.dart';

class _TutorialStepData {
  const _TutorialStepData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.points,
    required this.accent,
    required this.secondaryAccent,
    required this.icon,
    required this.chips,
    this.useBrandLogo = false,
  });

  final String badge;
  final String title;
  final String subtitle;
  final List<String> points;
  final Color accent;
  final Color secondaryAccent;
  final IconData icon;
  final List<String> chips;
  final bool useBrandLogo;
}

class WelcomeTutorialScreen extends StatefulWidget {
  const WelcomeTutorialScreen({
    super.key,
    required this.onFinish,
  });

  final VoidCallback onFinish;

  @override
  State<WelcomeTutorialScreen> createState() => _WelcomeTutorialScreenState();
}

class _WelcomeTutorialScreenState extends State<WelcomeTutorialScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<_TutorialStepData> _steps = <_TutorialStepData>[
    _TutorialStepData(
      badge: 'WELCOME',
      title: 'Welcome to Connecta-Community',
      subtitle:
          'Your all-in-one residential community hub for Coimbatore-Senjerimalai — designed to be fast, private, and easy to use on mobile and desktop.',
      points: <String>[
        'Fixed permanently to Coimbatore-Senjerimalai (no location selection needed).',
        'Sign in securely as a Resident, Owner / Coordinator, or Administrator.',
        'Works offline-ready with instant local saving on your device.',
      ],
      accent: AppTheme.royalBlue,
      secondaryAccent: AppTheme.skyAccent,
      icon: Icons.home_rounded,
      chips: <String>['Fixed Location', 'Role-Based Access', 'Offline Ready'],
      useBrandLogo: true,
    ),
    _TutorialStepData(
      badge: 'FLATS & RENTALS',
      title: 'Apartments & Rental Homes',
      subtitle:
          'Browse every building clearly with flat-level ownership status and a dedicated separate Rental Building view.',
      points: <String>[
        '3 apartment buildings (A, B, C) with 10 flats each — 30 flats total.',
        '19 Sold flats and 11 Unsold flats clearly tracked across all 3 buildings.',
        'Separate 6-house Rental Building (R-1 to R-6): 3 Occupied & 3 Vacant.',
      ],
      accent: AppTheme.oceanBlue,
      secondaryAccent: AppTheme.skyAccent,
      icon: Icons.apartment_rounded,
      chips: <String>['30 Flats', '19 Sold · 11 Unsold', '6 Rental Houses'],
    ),
    _TutorialStepData(
      badge: 'DIRECTORY & PRIVACY',
      title: 'Community Directory & Privacy',
      subtitle:
          'Find official apartment and rental unit details while protecting everyone’s personal contact privacy.',
      points: <String>[
        'Official directory lists 19 apartment owners and 3 rented families.',
        'Personal phone numbers for owners, tenants, and residents stay private.',
        'Only authorized Administrators can add, edit, or delete directory records.',
      ],
      accent: Color(0xFF0F766E),
      secondaryAccent: AppTheme.verifiedGreen,
      icon: Icons.verified_user_rounded,
      chips: <String>['22 Official Units', 'Private Phones', 'Admin-Only Edits'],
    ),
    _TutorialStepData(
      badge: 'CALL PORTAL',
      title: 'Service Call Portal & Ratings',
      subtitle:
          'Reach trusted local service categories quickly and share helpful 5-star ratings and reviews.',
      points: <String>[
        '7 categories with 36 provider profiles: Plumbing, Electrical, Water, Cleaning, Security, Carpentry & Maintenance.',
        'Tap any category card to see every provider separately with rating and availability.',
        'Call Now unlocks only after an Administrator enters and verifies a real number.',
      ],
      accent: Color(0xFFD97706),
      secondaryAccent: AppTheme.pinnedAmber,
      icon: Icons.call_rounded,
      chips: <String>['7 Categories', '36 Profiles', '5-Star Reviews'],
    ),
    _TutorialStepData(
      badge: 'ISSUES & TRACKING',
      title: 'Issue Portal & Live Tracking',
      subtitle:
          'Report community concerns in seconds and track progress step by step using your unique Complaint ID.',
      points: <String>[
        'Report across 8 categories with descriptions, priority level, and optional photos.',
        'Every report receives a unique CMP-YYYY-XXXX ID and alerts the Coordinator.',
        'Track 5 stages: Submitted → Under Review → Provider Assigned → In Progress → Resolved.',
      ],
      accent: Color(0xFF6D28D9),
      secondaryAccent: Color(0xFF8B5CF6),
      icon: Icons.track_changes_rounded,
      chips: <String>['8 Categories', 'Unique CMP ID', '5-Stage Tracking'],
    ),
    _TutorialStepData(
      badge: 'UPDATES & SAFETY',
      title: 'Announcements & 112 Emergency',
      subtitle:
          'Stay informed about community updates and reach emergency services in one tap whenever you need urgent help.',
      points: <String>[
        'Read water, electricity, cleaning, maintenance, and meeting notices published by Admins.',
        'Tap 112 SOS anytime for India’s unified 112 helpline, Ambulance (108), Fire (101), and Police (100).',
        'You can replay this guide anytime from Community & Settings.',
      ],
      accent: Color(0xFFB91C1C),
      secondaryAccent: AppTheme.emergencyRed,
      icon: Icons.emergency_rounded,
      chips: <String>['6 Notice Types', '112 Helpline', '108 · 101 · 100'],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentIndex >= _steps.length - 1) {
      widget.onFinish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _previous() {
    if (_currentIndex <= 0) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLast = _currentIndex == _steps.length - 1;
    final currentStep = _steps[_currentIndex];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                  child: Row(
                    children: [
                      const BrandLogo(size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appShortName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Step ${_currentIndex + 1} of ${_steps.length}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onFinish,
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_currentIndex + 1) / _steps.length,
                      minHeight: 5,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        currentStep.accent,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _steps.length,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemBuilder: (context, index) => _TutorialPageCard(
                      step: _steps[index],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(_steps.length, (idx) {
                          final active = idx == _currentIndex;
                          return GestureDetector(
                            onTap: () => _pageController.animateToPage(
                              idx,
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutCubic,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: active ? 26 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: active
                                    ? currentStep.accent
                                    : colors.outlineVariant,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (_currentIndex > 0) ...[
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _previous,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                ),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                ),
                                label: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ] else ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: widget.onFinish,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                ),
                                child: const Text('Skip Tour'),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: _next,
                              style: FilledButton.styleFrom(
                                backgroundColor: currentStep.accent,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 48),
                              ),
                              icon: Icon(
                                isLast
                                    ? Icons.rocket_launch_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 19,
                              ),
                              label: Text(
                                isLast ? 'Get Started' : 'Next',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TutorialPageCard extends StatelessWidget {
  const _TutorialPageCard({required this.step});

  final _TutorialStepData step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppTheme.cardBorderColor(context)),
          boxShadow: AppTheme.softShadow(context),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[step.accent, step.secondaryAccent],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          step.badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const FixedLocationBanner(
                        compact: true,
                        onDarkBackground: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: step.useBrandLogo
                        ? Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x28000000),
                                  blurRadius: 16,
                                  offset: Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const BrandLogo(size: 56),
                          )
                        : Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              step.icon,
                              color: Colors.white,
                              size: 44,
                            ),
                          ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    step.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 13.5,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: step.chips
                        .map(
                          (chip) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: step.accent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              chip,
                              style: TextStyle(
                                color: step.accent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  ...step.points.map(
                    (point) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: step.accent.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: step.accent,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              point,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.38,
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
      ),
    );
  }
}
