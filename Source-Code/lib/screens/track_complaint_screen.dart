import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_issue.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/fixed_location_banner.dart';

class TrackComplaintScreen extends StatefulWidget {
  const TrackComplaintScreen({
    super.key,
    required this.controller,
    required this.authController,
    this.initialComplaintId,
  });

  final CommunityController controller;
  final AuthController authController;
  final String? initialComplaintId;

  @override
  State<TrackComplaintScreen> createState() => _TrackComplaintScreenState();
}

class _TrackComplaintScreenState extends State<TrackComplaintScreen> {
  late final TextEditingController _idController;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    final initial = (widget.initialComplaintId ?? '').trim();
    _idController = TextEditingController(text: initial);
    _activeQuery = initial;
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _lookup(String rawId) {
    final trimmed = rawId.trim();
    _idController.text = trimmed;
    setState(() => _activeQuery = trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.controller,
        widget.authController,
      ]),
      builder: (context, _) {
        final user = widget.authController.currentUser;
        final myComplaints = user == null
            ? const <CommunityIssue>[]
            : widget.controller.issuesByReporter(user.id);
        final matched = _activeQuery.isEmpty
            ? null
            : widget.controller.issueByComplaintId(_activeQuery);

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Track Complaint')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 680;
                    final hPad = isWide ? 24.0 : 16.0;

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
                                'Track Your Complaint',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Enter your unique Complaint ID (e.g. CMP-${DateTime.now().year}-0001) to view live progress across all 5 stages.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _idController,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      textInputAction: TextInputAction.search,
                                      onSubmitted: _lookup,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'CMP-2026-0001',
                                        filled: true,
                                        fillColor: Colors.white,
                                        prefixIcon: Icon(
                                          Icons.confirmation_number_rounded,
                                          color: colors.primary,
                                        ),
                                        suffixIcon: _idController.text.isEmpty
                                            ? null
                                            : IconButton(
                                                tooltip: 'Clear ID',
                                                onPressed: () => _lookup(''),
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _lookup(_idController.text),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppTheme.royalBlue,
                                      minimumSize: const Size(0, 50),
                                    ),
                                    icon: const Icon(Icons.search_rounded),
                                    label: const Text('Track'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (myComplaints.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'My Submitted Complaints',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: myComplaints
                                .map(
                                  (issue) => ChoiceChip(
                                    avatar: Icon(
                                      issue.status.icon,
                                      size: 16,
                                      color: issue.status.color,
                                    ),
                                    label: Text(
                                      '${issue.displayComplaintId} · ${issue.status.label}',
                                    ),
                                    selected: matched?.id == issue.id,
                                    onSelected: (_) =>
                                        _lookup(issue.displayComplaintId),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (_activeQuery.isEmpty)
                          const EmptyState(
                            icon: Icons.track_changes_rounded,
                            title: 'Enter a Complaint ID',
                            message:
                                'Type the CMP-YYYY-XXXX ID received after submitting your issue, or select one of your complaints above.',
                          )
                        else if (matched == null)
                          EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Complaint ID not found',
                            message:
                                'No complaint matched "$_activeQuery". Verify the exact CMP-YYYY-XXXX code and try again.',
                            actionLabel: 'Clear Search',
                            onAction: () => _lookup(''),
                          )
                        else ...[
                          _TrackedSummaryCard(issue: matched),
                          const SizedBox(height: 16),
                          _FiveStageStepperCard(
                            currentStatus: matched.status,
                            isWide: isWide,
                          ),
                          const SizedBox(height: 16),
                          _StatusHistoryCard(issue: matched),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TrackedSummaryCard extends StatelessWidget {
  const _TrackedSummaryCard({required this.issue});

  final CommunityIssue issue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusColor = issue.status.color;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _BadgePill(
                icon: Icons.confirmation_number_rounded,
                label: issue.displayComplaintId,
                color: colors.primary,
              ),
              _BadgePill(
                icon: issue.status.icon,
                label: issue.status.label,
                color: statusColor,
              ),
              _BadgePill(
                icon: issue.category.icon,
                label: issue.category.label,
                color: issue.category.color,
              ),
              _BadgePill(
                icon: issue.priority.icon,
                label: '${issue.priority.label} Priority',
                color: issue.priority.color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            issue.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            issue.description,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          if (issue.locationNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 15,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    issue.locationNote,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (issue.isAssigned) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.verifiedGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.verifiedGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.engineering_rounded,
                    color: AppTheme.verifiedGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Assigned Provider: ${issue.assignedProviderName} · ${issue.assignedProviderCategory}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (issue.adminNote.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Latest Review Note: ${issue.adminNote}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FiveStageStepperCard extends StatelessWidget {
  const _FiveStageStepperCard({
    required this.currentStatus,
    required this.isWide,
  });

  final IssueStatus currentStatus;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final stages = IssueStatus.values;
    final activeIdx = currentStatus.stepIndex;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Complaint Progress (5 Stages)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List<Widget>.generate(stages.length * 2 - 1, (i) {
                if (i.isOdd) {
                  final leftStageIdx = i ~/ 2;
                  final reached = leftStageIdx < activeIdx;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17),
                      child: Container(
                        height: 3,
                        color: reached
                            ? AppTheme.verifiedGreen
                            : colors.outlineVariant.withValues(alpha: 0.55),
                      ),
                    ),
                  );
                }
                final stage = stages[i ~/ 2];
                final completed = stage.stepIndex < activeIdx;
                final current = stage.stepIndex == activeIdx;
                final circleColor = completed
                    ? AppTheme.verifiedGreen
                    : current
                        ? stage.color
                        : colors.surfaceContainerHighest;
                final iconColor = (completed || current)
                    ? Colors.white
                    : colors.onSurfaceVariant;

                return SizedBox(
                  width: 96,
                  child: Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: circleColor,
                          shape: BoxShape.circle,
                          boxShadow: current
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: stage.color.withValues(alpha: 0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          completed ? Icons.check_rounded : stage.icon,
                          color: iconColor,
                          size: 19,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stage.label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: (completed || current)
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: current
                              ? stage.color
                              : (completed
                                  ? colors.onSurface
                                  : colors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            )
          else
            Column(
              children: List<Widget>.generate(stages.length, (idx) {
                final stage = stages[idx];
                final completed = idx < activeIdx;
                final current = idx == activeIdx;
                final isLast = idx == stages.length - 1;
                final circleColor = completed
                    ? AppTheme.verifiedGreen
                    : current
                        ? stage.color
                        : colors.surfaceContainerHighest;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: circleColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            completed ? Icons.check_rounded : stage.icon,
                            color: (completed || current)
                                ? Colors.white
                                : colors.onSurfaceVariant,
                            size: 17,
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 3,
                            height: 28,
                            color: completed
                                ? AppTheme.verifiedGreen
                                : colors.outlineVariant.withValues(alpha: 0.5),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 5, bottom: 10),
                        child: Text(
                          stage.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: (completed || current)
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: current
                                ? stage.color
                                : (completed
                                    ? colors.onSurface
                                    : colors.onSurfaceVariant),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _StatusHistoryCard extends StatelessWidget {
  const _StatusHistoryCard({required this.issue});

  final CommunityIssue issue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final events = issue.effectiveHistory.reversed.toList(growable: false);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status History',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...events.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: event.status.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      event.status.icon,
                      size: 16,
                      color: event.status.color,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.status.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: event.status.color,
                          ),
                        ),
                        Text(
                          [
                            Formatters.fullDate(event.timestamp),
                            if (event.updatedBy.isNotEmpty)
                              'by ${event.updatedBy}',
                          ].join(' · '),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (event.note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              event.note,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
