import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/user_account.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/brand_logo.dart';
import '../widgets/fixed_location_banner.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({
    super.key,
    required this.controller,
    required this.authController,
    required this.onOpenDirectoryBlock,
  });

  final CommunityController controller;
  final AuthController authController;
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
            icon: const Icon(Icons.copy_rounded),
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
      listenable: Listenable.merge(<Listenable>[controller, authController]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final counts = controller.blockCounts;
        final total =
            controller.totalResidents == 0 ? 1 : controller.totalResidents;
        final user = authController.currentUser;
        final perms = authController.permissions;
        final pendingCoords = authController.pendingCoordinatorCount;

        final accountCard = user == null
            ? null
            : _SurfacePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: AppTheme.avatarGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            Formatters.initials(user.fullName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            user.role.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (user.requestedCoordinator &&
                        user.role == UserRole.resident) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.pinnedAmber.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Owner / Coordinator upgrade request is pending Administrator approval.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.pinnedAmber,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            user.role.description,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: authController.logout,
                          icon: const Icon(Icons.logout_rounded, size: 17),
                          label: const Text('Sign Out'),
                        ),
                      ],
                    ),
                  ],
                ),
              );

        final officeCard = _SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.business_rounded, size: 19, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Community Office',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              const FixedLocationBanner(
                helperText:
                    'Permanently locked for this app. Users are never asked to choose a village, location, or community.',
              ),
              const SizedBox(height: 10),
              _InfoTile(
                icon: Icons.schedule_rounded,
                label: 'Office Hours',
                value: AppConstants.officeHours,
              ),
              _InfoTile(
                icon: Icons.phone_rounded,
                label: 'Office Desk (Sample)',
                value: AppConstants.officePhone,
                onCopy: () => _copyOfficeField(
                  context,
                  'office phone',
                  AppConstants.officePhone,
                ),
              ),
              _InfoTile(
                icon: Icons.email_rounded,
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
        );

        final blocksCard = _SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.apartment_rounded, size: 19, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Directory by Block / Zone',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...controller.availableBlocks.map((block) {
                final count = counts[block] ?? 0;
                final fraction = count / total;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onOpenDirectoryBlock(block),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                block,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$count',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: fraction.clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: colors.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );

        final appearanceCard = _SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.palette_rounded, size: 19, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Appearance',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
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
                      icon: Icon(Icons.brightness_auto_rounded),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_rounded),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_rounded),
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
        );

        final dataCard = Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.cardBorderColor(context)),
            boxShadow: AppTheme.softShadow(context),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.emergency_rounded,
                  color: AppTheme.emergencyRed,
                ),
                title: const Text(
                  'Emergency Help (112)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.emergencyRed,
                  ),
                ),
                subtitle: const Text(
                  'India 112 · Ambulance (108), Fire (101), Police (100)',
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.emergencyRed,
                ),
                onTap: () => AppRoutes.openEmergencyHelp(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.report_problem_rounded,
                  color: AppTheme.pinnedAmber,
                ),
                title: const Text(
                  'Issue Portal',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${controller.activeIssuesCount} active · Report or track community issues',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppRoutes.openIssuePortal(
                  context,
                  controller: controller,
                  authController: authController,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  Icons.campaign_rounded,
                  color: colors.primary,
                ),
                title: const Text(
                  'Community Announcements',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${controller.announcements.length} notice(s) · Water, electricity, cleaning & meetings',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppRoutes.openAnnouncements(
                  context,
                  controller: controller,
                  authController: authController,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text(
                  'How It Works & Support',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Permanent guide for every feature, FAQs & community office support',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppRoutes.openHowItWorks(
                  context,
                  controller: controller,
                  authController: authController,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text(
                  'View App Tutorial',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Replay the 6-step guide covering every Connecta-Community feature',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => AppRoutes.openWelcomeTutorial(context),
              ),
              const Divider(height: 1),
              if (perms.canAccessAdminManagement) ...[
                ListTile(
                  leading: const Icon(Icons.dashboard_customize_rounded),
                  title: const Text(
                    'Admin Management',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Add, edit & delete apartment, rental, resident & service provider records',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openAdminManagement(
                    context,
                    controller: controller,
                    authController: authController,
                  ),
                ),
                const Divider(height: 1),
              ],
              if (perms.canManageUsers) ...[
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded),
                  title: const Text(
                    'Manage Users & Roles',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    pendingCoords > 0
                        ? '$pendingCoords coordinator approval request(s) pending'
                        : 'Assign Resident, Owner/Coordinator & Admin roles',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openUserManagement(
                    context,
                    authController: authController,
                  ),
                ),
                const Divider(height: 1),
              ],
              if (perms.canExportBackup) ...[
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: const Text(
                    'Export Directory Backup (JSON)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Copy all residents and contacts for backup',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showExportDialog(context),
                ),
              ],
              if (perms.canImportBackup) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.upload_rounded),
                  title: const Text(
                    'Import Directory Backup (JSON)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Merge or restore from a JSON backup',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showImportDialog(context),
                ),
              ],
              if (perms.canResetSampleData) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.restart_alt_rounded,
                    color: AppTheme.emergencyRed,
                  ),
                  title: const Text(
                    'Reset Sample Data',
                    style: TextStyle(
                      color: AppTheme.emergencyRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Restore default Coimbatore-Senjerimalai records',
                  ),
                  onTap: () => _confirmReset(context),
                ),
              ],
              if (!perms.canExportBackup && !perms.canManageUsers)
                const ListTile(
                  leading: Icon(Icons.lock_outline_rounded),
                  title: Text(
                    'Directory Administration',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Backups, resets, and user roles are managed by Owners/Coordinators and Administrators.',
                  ),
                ),
            ],
          ),
        );

        final aboutCard = _SurfacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_rounded, size: 19, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'About ${AppConstants.appName}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Version ${AppConstants.appVersion} · Offline-first local directory stored on this device using SharedPreferences. Initial profiles are fictional placeholders until updated by the administrator.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Community & Settings')),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 860;
                    final hPad = isWide ? 24.0 : 16.0;

                    return ListView(
                      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
                      children: [
                        Container(
                          padding: EdgeInsets.all(isWide ? 24 : 20),
                          decoration: BoxDecoration(
                            gradient: AppTheme.heroGradient(context),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x221565C0),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const BrandLogo(size: 56, onDarkBackground: true),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      AppConstants.communityName,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppConstants.locationDetail,
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    if (accountCard != null) ...[
                                      accountCard,
                                      const SizedBox(height: 16),
                                    ],
                                    officeCard,
                                    const SizedBox(height: 16),
                                    blocksCard,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  children: [
                                    appearanceCard,
                                    const SizedBox(height: 16),
                                    dataCard,
                                    const SizedBox(height: 16),
                                    aboutCard,
                                  ],
                                ),
                              ),
                            ],
                          )
                        else ...[
                          if (accountCard != null) ...[
                            accountCard,
                            const SizedBox(height: 16),
                          ],
                          officeCard,
                          const SizedBox(height: 16),
                          blocksCard,
                          const SizedBox(height: 16),
                          appearanceCard,
                          const SizedBox(height: 16),
                          dataCard,
                          const SizedBox(height: 16),
                          aboutCard,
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

class _SurfacePanel extends StatelessWidget {
  const _SurfacePanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
        boxShadow: AppTheme.softShadow(context),
      ),
      padding: const EdgeInsets.all(16),
      child: child,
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
      final normalizedNote = result.normalizedLocationCount > 0
          ? ' · ${result.normalizedLocationCount} locked to ${AppConstants.location}'
          : '';
      widget.hostMessenger.showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${result.residents.length} residents & '
            '${result.contacts.length} contacts$skippedNote$normalizedNote',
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
          icon: const Icon(Icons.upload_rounded),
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
      padding: const EdgeInsets.symmetric(vertical: 7),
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
                    fontWeight: FontWeight.w700,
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
              icon: Icon(Icons.copy_rounded, size: 17, color: colors.primary),
            ),
        ],
      ),
    );
  }
}
