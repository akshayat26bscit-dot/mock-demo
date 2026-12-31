import 'package:material_ui/material_ui.dart';

import '../models/community_announcement.dart';
import '../utils/validators.dart';
import 'fixed_location_banner.dart';

class AnnouncementFormSheet extends StatefulWidget {
  const AnnouncementFormSheet({
    super.key,
    required this.announcementId,
    required this.authorName,
    this.existing,
  });

  final String announcementId;
  final String authorName;
  final CommunityAnnouncement? existing;

  static Future<CommunityAnnouncement?> show(
    BuildContext context, {
    required String announcementId,
    required String authorName,
    CommunityAnnouncement? existing,
  }) {
    return showModalBottomSheet<CommunityAnnouncement>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AnnouncementFormSheet(
        announcementId: announcementId,
        authorName: authorName,
        existing: existing,
      ),
    );
  }

  @override
  State<AnnouncementFormSheet> createState() => _AnnouncementFormSheetState();
}

class _AnnouncementFormSheetState extends State<AnnouncementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _messageController;
  late final TextEditingController _effectiveDateController;
  late AnnouncementCategory _category;
  late bool _isPinned;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _messageController = TextEditingController(text: existing?.message ?? '');
    _effectiveDateController =
        TextEditingController(text: existing?.effectiveDate ?? '');
    _category = existing?.category ?? AnnouncementCategory.waterInterruption;
    _isPinned = existing?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _effectiveDateController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final existing = widget.existing;
    Navigator.of(context).pop(
      CommunityAnnouncement(
        id: existing?.id ?? widget.announcementId,
        title: _titleController.text.trim(),
        category: _category,
        message: _messageController.text.trim(),
        effectiveDate: _effectiveDateController.text.trim(),
        authorName: existing?.authorName ?? widget.authorName,
        isPinned: _isPinned,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isEditing ? 'Edit Announcement' : 'Publish Community Update',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: FixedLocationBanner(compact: true),
              ),
              const SizedBox(height: 14),
              Text(
                'Category',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AnnouncementCategory.values.map((cat) {
                  final selected = cat == _category;
                  return ChoiceChip(
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected ? Colors.white : cat.color,
                    ),
                    label: Text(cat.label),
                    selected: selected,
                    selectedColor: cat.color,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : colors.onSurface,
                    ),
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Announcement Title *',
                  hintText: 'e.g. Overhead tank cleaning scheduled',
                  prefixIcon: Icon(Icons.campaign_outlined),
                ),
                validator: (value) =>
                    Validators.requiredText(value, 'a title'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Details / Notice Message *',
                  hintText:
                      'Share affected buildings, timings, and any preparation tips...',
                  alignLabelWithHint: true,
                ),
                validator: (value) =>
                    Validators.requiredText(value, 'announcement details'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _effectiveDateController,
                decoration: const InputDecoration(
                  labelText: 'Schedule / Effective Time (optional)',
                  hintText: 'e.g. Sunday, 9:00 AM - 12:00 PM',
                  prefixIcon: Icon(Icons.event_outlined),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pin to top as priority notice'),
                subtitle: const Text(
                  'Keeps this announcement highlighted above regular updates',
                ),
                value: _isPinned,
                onChanged: (val) => setState(() => _isPinned = val),
              ),
              const SizedBox(height: 14),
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
                      onPressed: _save,
                      icon: const Icon(Icons.publish_rounded),
                      label: Text(isEditing ? 'Update Notice' : 'Publish'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
