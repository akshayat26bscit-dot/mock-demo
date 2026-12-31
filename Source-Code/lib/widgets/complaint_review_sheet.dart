import 'package:material_ui/material_ui.dart';

import '../models/community_contact.dart';
import '../models/community_issue.dart';
import '../theme/app_theme.dart';

class ComplaintReviewResult {
  const ComplaintReviewResult({
    required this.status,
    required this.adminNote,
    this.assignedProvider,
    this.clearAssignment = false,
  });

  final IssueStatus status;
  final String adminNote;
  final CommunityContact? assignedProvider;
  final bool clearAssignment;
}

class ComplaintReviewSheet extends StatefulWidget {
  const ComplaintReviewSheet({
    super.key,
    required this.issue,
    required this.providers,
  });

  final CommunityIssue issue;
  final List<CommunityContact> providers;

  static Future<ComplaintReviewResult?> show(
    BuildContext context, {
    required CommunityIssue issue,
    required List<CommunityContact> providers,
  }) {
    return showModalBottomSheet<ComplaintReviewResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ComplaintReviewSheet(
        issue: issue,
        providers: providers,
      ),
    );
  }

  @override
  State<ComplaintReviewSheet> createState() => _ComplaintReviewSheetState();
}

class _ComplaintReviewSheetState extends State<ComplaintReviewSheet> {
  late IssueStatus _status;
  late String _selectedProviderId;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _status = widget.issue.status;
    final hasExisting = widget.providers
        .any((p) => p.id == widget.issue.assignedProviderId);
    _selectedProviderId =
        hasExisting ? widget.issue.assignedProviderId : '';
    _noteController = TextEditingController(text: widget.issue.adminNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  CommunityContact? get _selectedProvider {
    if (_selectedProviderId.isEmpty) return null;
    for (final p in widget.providers) {
      if (p.id == _selectedProviderId) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final issue = widget.issue;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: issue.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    issue.category.icon,
                    color: issue.category.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Review Complaint',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${issue.displayComplaintId} · ${issue.category.label} · ${issue.priority.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.cardBorderColor(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    issue.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    issue.description,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reported by ${issue.reporterName}'
                    '${issue.reporterUnit.isNotEmpty ? ' · ${issue.reporterUnit}' : ''}'
                    '${issue.locationNote.isNotEmpty ? ' · ${issue.locationNote}' : ''}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (issue.hasPhotos) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${issue.photos.length} photo attachment(s): '
                      '${issue.photos.map((p) => p.fileName).join(', ')}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<IssueStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Complaint Status',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: IssueStatus.values
                  .map(
                    (s) => DropdownMenuItem<IssueStatus>(
                      value: s,
                      child: Text(s.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedProviderId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Assign Service Provider',
                helperText:
                    'Matching category providers are listed first for quick assignment.',
                prefixIcon: Icon(Icons.engineering_rounded),
              ),
              items: <DropdownMenuItem<String>>[
                const DropdownMenuItem<String>(
                  value: '',
                  child: Text('Unassigned (no provider yet)'),
                ),
                ...widget.providers.map(
                  (provider) => DropdownMenuItem<String>(
                    value: provider.id,
                    child: Text(
                      '${provider.name} · ${provider.category}'
                      '${provider.hasVerifiedPhone ? ' (Verified)' : ' (Fictional)'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedProviderId = value ?? '';
                  if (_selectedProviderId.isNotEmpty &&
                      (_status == IssueStatus.submitted ||
                          _status == IssueStatus.underReview)) {
                    _status = IssueStatus.providerAssigned;
                  }
                });
              },
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Coordinator / Admin Review Note (optional)',
                hintText: 'Inspection notes, visit schedule, or resolution...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () {
                      final provider = _selectedProvider;
                      Navigator.of(context).pop(
                        ComplaintReviewResult(
                          status: _status,
                          adminNote: _noteController.text.trim(),
                          assignedProvider: provider,
                          clearAssignment:
                              provider == null && widget.issue.isAssigned,
                        ),
                      );
                    },
                    icon: const Icon(Icons.assignment_turned_in_rounded),
                    label: const Text('Save Review & Assign'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
