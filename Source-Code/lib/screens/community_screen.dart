import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({
    super.key,
    required this.controller,
    required this.onOpenDirectoryBlock,
  });

  final CommunityController controller;
  final ValueChanged<String> onOpenDirectoryBlock;

  Future<void> _copyOfficeField(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied $label')),
    );
  }

  Future<void> _showExportDialog(BuildContext context) async {
    final jsonText = controller.exportBackupJson();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export Directory JSON'),
        content: SizedBox(
          width: 480,
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${controller.totalResidents} residents and '
                '${controller.contacts.length} essential contacts ready to copy.',
                style: Theme.of(dialogContext).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(dialogContext)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      jsonText,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(dialogContext);
              await Clipboard.setData(ClipboardData(text: jsonText));
              nav.pop();
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Directory JSON copied to clipboard'),
                ),
              );
            },
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _ImportBackupDialog(
        controller: controller,
        hostMessenger: ScaffoldMessenger.of(context),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset sample directory data?'),
        content: const Text(
          'This restores the default Coimbatore-Senjerimalai sample residents and essential contacts, replacing local edits.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.emergencyRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset Data'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await controller.resetSampleData();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Restored default Senjerimalai sample directory'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final counts = controller.blockCounts;
        final total = controller.totalResidents == 0 ? 1 : controller.totalResidents;

        return Scaffold(
          appBar: AppBar(title: const Text('Community & Settings')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.holiday_village_outlined,
                                    color: colors.onPrimaryContainer,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppConstants.communityName,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        AppConstants.locationDetail,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            const Divider(height: 1),
                            const SizedBox(height: 10),
                            _InfoTile(
                              icon: Icons.schedule_outlined,
                              label: 'Office Hours',
                              value: AppConstants.officeHours,
                            ),
                            _InfoTile(
                              icon: Icons.phone_outlined,
                              label: 'Office Desk (Sample)',
                              value: AppConstants.officePhone,
                              onCopy: () => _copyOfficeField(
                                context,
                                'office phone',
                                AppConstants.officePhone,
                              ),
                            ),
                            _InfoTile(
                              icon: Icons.email_outlined,
                              label: 'Office Email (Sample)',
                              value: AppConstants.officeEmail,
                              onCopy: () => _copyOfficeField(
                                context,
                                'office email',
                                AppConstants.officeEmail,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Directory by Block / Zone',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...controller.availableBlocks.map((block) {
                              final count = counts[block] ?? 0;
                              final fraction = count / total;
                              return InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => onOpenDirectoryBlock(block),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 7),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              block,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '$count',
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: LinearProgressIndicator(
                                          value: fraction.clamp(0.0, 1.0),
                                          minHeight: 7,
                                          backgroundColor:
                                              colors.surfaceContainerHighest,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Appearance',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<ThemeMode>(
                                showSelectedIcon: false,
                                segments: const [
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.system,
                                    label: Text('System'),
                                    icon: Icon(Icons.brightness_auto_outlined),
                                  ),
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.light,
                                    label: Text('Light'),
                                    icon: Icon(Icons.light_mode_outlined),
                                  ),
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.dark,
                                    label: Text('Dark'),
                                    icon: Icon(Icons.dark_mode_outlined),
                                  ),
                                ],
                                selected: <ThemeMode>{controller.themeMode},
                                onSelectionChanged: (selection) {
                                  if (selection.isNotEmpty) {
                                    controller.setThemeMode(selection.first);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.download_outlined),
                            title: const Text('Export Directory Backup (JSON)'),
                            subtitle: const Text(
                              'Copy all residents and contacts for backup',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _showExportDialog(context),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.upload_outlined),
                            title: const Text('Import Directory Backup (JSON)'),
                            subtitle: const Text(
                              'Merge or restore from a JSON backup',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _showImportDialog(context),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.restart_alt,
                              color: AppTheme.emergencyRed,
                            ),
                            title: const Text(
                              'Reset Sample Data',
                              style: TextStyle(color: AppTheme.emergencyRed),
                            ),
                            subtitle: const Text(
                              'Restore default Coimbatore-Senjerimalai records',
                            ),
                            onTap: () => _confirmReset(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'About ${AppConstants.appName}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Version ${AppConstants.appVersion} · Offline-first local directory stored securely on this device using SharedPreferences. Initial records are synthetic sample data for demonstration.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImportBackupDialog extends StatefulWidget {
  const _ImportBackupDialog({
    required this.controller,
    required this.hostMessenger,
  });

  final CommunityController controller;
  final ScaffoldMessengerState hostMessenger;

  @override
  State<_ImportBackupDialog> createState() => _ImportBackupDialogState();
}

class _ImportBackupDialogState extends State<_ImportBackupDialog> {
  final TextEditingController _textController = TextEditingController();
  bool _replaceExisting = false;
  String? _errorText;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    try {
      final nav = Navigator.of(context);
      final result = await widget.controller.importBackupJson(
        _textController.text,
        replaceExisting: _replaceExisting,
      );
      nav.pop();
      final skippedNote =
          result.skippedCount > 0 ? ' (${result.skippedCount} skipped)' : '';
      widget.hostMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${result.residents.length} residents & '
            '${result.contacts.length} contacts$skippedNote',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorText = e is FormatException
            ? e.message
            : 'Invalid JSON format. Please check and try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import Directory JSON'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Paste an exported Connecta-Community JSON backup or a JSON array of resident records.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _textController,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: '{"residents": [...], "contacts": [...]}',
                  errorText: _errorText,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Replace existing directory'),
                subtitle: const Text('Off merges records by ID'),
                value: _replaceExisting,
                onChanged: (value) =>
                    setState(() => _replaceExisting = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.upload_outlined),
          label: const Text('Import'),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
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
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            IconButton(
              tooltip: 'Copy $label',
              visualDensity: VisualDensity.compact,
              onPressed: onCopy,
              icon: const Icon(Icons.copy_outlined, size: 17),
            ),
        ],
      ),
    );
  }
}
