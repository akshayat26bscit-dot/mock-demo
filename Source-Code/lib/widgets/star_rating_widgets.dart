import 'package:material_ui/material_ui.dart';

import '../models/provider_review.dart';
import '../theme/app_theme.dart';

class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.size = 18,
  });

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (index) {
        final starNumber = index + 1;
        final IconData icon;
        if (rating >= starNumber - 0.25) {
          icon = Icons.star_rounded;
        } else if (rating >= starNumber - 0.75) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(
          icon,
          size: size,
          color: AppTheme.pinnedAmber,
        );
      }),
    );
  }
}

class ReviewSubmissionResult {
  const ReviewSubmissionResult({
    required this.rating,
    required this.comment,
  });

  final int rating;
  final String comment;
}

class ReviewFormSheet extends StatefulWidget {
  const ReviewFormSheet({
    super.key,
    required this.providerName,
    this.existing,
  });

  final String providerName;
  final ProviderReview? existing;

  static Future<ReviewSubmissionResult?> show(
    BuildContext context, {
    required String providerName,
    ProviderReview? existing,
  }) {
    return showModalBottomSheet<ReviewSubmissionResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ReviewFormSheet(
        providerName: providerName,
        existing: existing,
      ),
    );
  }

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  late int _rating;
  late final TextEditingController _commentController;

  static const List<String> _labels = <String>[
    'Poor',
    'Fair',
    'Good',
    'Very Good',
    'Excellent',
  ];

  @override
  void initState() {
    super.initState();
    _rating = widget.existing?.rating ?? 5;
    _commentController = TextEditingController(
      text: widget.existing?.comment ?? '',
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Rate & Review' : 'Edit Your Review',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.providerName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(5, (index) {
                  final star = index + 1;
                  final selected = star <= _rating;
                  return IconButton(
                    tooltip: '$star star${star == 1 ? '' : 's'}',
                    onPressed: () => setState(() => _rating = star),
                    iconSize: 38,
                    icon: Icon(
                      selected ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: AppTheme.pinnedAmber,
                    ),
                  );
                }),
              ),
            ),
            Center(
              child: Text(
                '$_rating / 5 · ${_labels[_rating - 1]}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppTheme.pinnedAmber,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Written review (optional)',
                hintText:
                    'Share punctuality, service quality, or helpful feedback...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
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
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop(
                        ReviewSubmissionResult(
                          rating: _rating,
                          comment: _commentController.text.trim(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.send_rounded),
                    label: Text(
                      widget.existing == null ? 'Submit Review' : 'Update',
                    ),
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
