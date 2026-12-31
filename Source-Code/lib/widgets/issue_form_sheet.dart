import 'package:material_ui/material_ui.dart';

import '../models/community_issue.dart';
import '../models/user_account.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import 'fixed_location_banner.dart';

class IssueFormSheet extends StatefulWidget {
  const IssueFormSheet({
    super.key,
    required this.issueId,
    required this.reporter,
    this.initialCategory,
  });

  final String issueId;
  final UserAccount reporter;
  final IssueCategory? initialCategory;

  static Future<CommunityIssue?> show(
    BuildContext context, {
    required String issueId,
    required UserAccount reporter,
    IssueCategory? initialCategory,
  }) {
    return showModalBottomSheet<CommunityIssue>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => IssueFormSheet(
        issueId: issueId,
        reporter: reporter,
        initialCategory: initialCategory,
      ),
    );
  }

  @override
  State<IssueFormSheet> createState() => _IssueFormSheetState();
}

class _IssueFormSheetState extends State<IssueFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final List<IssuePhotoAttachment> _photos = <IssuePhotoAttachment>[];

  late IssueCategory _category;
  IssuePriority _priority = IssuePriority.medium;

  static const int _maxPhotos = 4;
  static const List<String> _quickLocations = <String>[
    'Building A',
    'Building B',
    'Building C',
    'Rental Building',
    'Main Road / Gate',
    'Common Area',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory ?? IssueCategory.plumbing;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= _maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum $_maxPhotos photo attachments.')),
      );
      return;
    }
    final attachment = await showDialog<IssuePhotoAttachment>(
      context: context,
      builder: (_) => _AddPhotoDialog(
        photoId: 'pho-${DateTime.now().microsecondsSinceEpoch}-${_photos.length + 1}',
      ),
    );
    if (attachment == null || !mounted) return;
    setState(() => _photos.add(attachment));
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final issue = CommunityIssue(
      id: widget.issueId,
      title: _titleController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      priority: _priority,
      status: IssueStatus.submitted,
      locationNote: _locationController.text.trim(),
      reporterUserId: widget.reporter.id,
      reporterName: widget.reporter.fullName,
      reporterUnit: widget.reporter.unitLabel,
      photos: List<IssuePhotoAttachment>.from(_photos),
      createdAt: now,
      updatedAt: now,
    );
    Navigator.of(context).pop(issue);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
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
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _category.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_category.icon, color: _category.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Report Community Issue',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Reporting as ${widget.reporter.fullName} · ${widget.reporter.doorNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: FixedLocationBanner(compact: true),
              ),
              const SizedBox(height: 16),
              Text(
                '1. Choose Issue Category',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: IssueCategory.values.map((cat) {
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
              const SizedBox(height: 16),
              Text(
                '2. Describe the Issue',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Issue Title *',
                  hintText: 'e.g. Corridor tap leaking near A-104',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) =>
                    Validators.requiredText(value, 'an issue title'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Detailed Description *',
                  hintText: _category.hint,
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  final trimmed = (value ?? '').trim();
                  if (trimmed.isEmpty) {
                    return 'Please describe the issue.';
                  }
                  if (trimmed.length < 10) {
                    return 'Please provide at least 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Spot / Location inside Senjerimalai',
                  hintText: 'e.g. Building B, Ground Floor Staircase',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _quickLocations
                    .map(
                      (loc) => ActionChip(
                        label: Text(
                          loc,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            setState(() => _locationController.text = loc),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text(
                '3. Select Priority Level',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 460 ? 4 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 64,
                    ),
                    itemCount: IssuePriority.values.length,
                    itemBuilder: (context, index) {
                      final p = IssuePriority.values[index];
                      final selected = p == _priority;
                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => setState(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? p.color.withValues(alpha: 0.14)
                                : colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? p.color
                                  : AppTheme.cardBorderColor(context),
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(p.icon, size: 15, color: p.color),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      p.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: p.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '4. Optional Photos (${_photos.length}/$_maxPhotos)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addPhoto,
                    icon: const Icon(Icons.add_a_photo_rounded, size: 17),
                    label: const Text('Add Photo'),
                  ),
                ],
              ),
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
                    if (_photos.isEmpty)
                      Row(
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 20,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'No photos attached (optional). Tap "Add Photo" to attach a photo filename and caption.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _photos
                            .map(
                              (photo) => InputChip(
                                avatar: Icon(
                                  Icons.photo_rounded,
                                  size: 16,
                                  color: colors.primary,
                                ),
                                label: Text(
                                  photo.caption.isEmpty
                                      ? photo.fileName
                                      : '${photo.fileName} · ${photo.caption}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onDeleted: () => setState(
                                  () => _photos.removeWhere(
                                    (p) => p.id == photo.id,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      'Offline build note: device camera/gallery upload requires a native picker plugin; filenames and captions are saved with your report.',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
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
                      onPressed: _submit,
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Submit Issue'),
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

class _AddPhotoDialog extends StatefulWidget {
  const _AddPhotoDialog({required this.photoId});

  final String photoId;

  @override
  State<_AddPhotoDialog> createState() => _AddPhotoDialogState();
}

class _AddPhotoDialogState extends State<_AddPhotoDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fileNameController = TextEditingController();
  final TextEditingController _captionController = TextEditingController();

  @override
  void dispose() {
    _fileNameController.dispose();
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Attach Optional Photo'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _fileNameController,
              decoration: const InputDecoration(
                labelText: 'Photo File Name *',
                hintText: 'e.g. leaking_pipe.jpg',
                prefixIcon: Icon(Icons.image_outlined),
              ),
              validator: (value) =>
                  Validators.requiredText(value, 'a photo file name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _captionController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Short Caption (optional)',
                hintText: 'e.g. Near Building A ground floor valve',
                prefixIcon: Icon(Icons.short_text_rounded),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.of(context).pop(
              IssuePhotoAttachment(
                id: widget.photoId,
                fileName: _fileNameController.text.trim(),
                caption: _captionController.text.trim(),
              ),
            );
          },
          icon: const Icon(Icons.attach_file_rounded, size: 17),
          label: const Text('Attach'),
        ),
      ],
    );
  }
}
