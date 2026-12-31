import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/directory_filter.dart';

class DirectoryFilterSheet extends StatefulWidget {
  const DirectoryFilterSheet({
    super.key,
    required this.initialFilter,
    required this.availableBlocks,
  });

  final DirectoryFilter initialFilter;
  final List<String> availableBlocks;

  static Future<DirectoryFilter?> show(
    BuildContext context, {
    required DirectoryFilter initialFilter,
    required List<String> availableBlocks,
  }) {
    return showModalBottomSheet<DirectoryFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DirectoryFilterSheet(
        initialFilter: initialFilter,
        availableBlocks: availableBlocks,
      ),
    );
  }

  @override
  State<DirectoryFilterSheet> createState() => _DirectoryFilterSheetState();
}

class _DirectoryFilterSheetState extends State<DirectoryFilterSheet> {
  late DirectoryFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Organize & Filter Directory',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _draft = _draft.clearFacets().copyWith(
                              query: _draft.query,
                              sortBy: DirectorySortOption.nameAsc,
                              groupByBlock: false,
                            );
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Text(
                    'Sort by',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: DirectorySortOption.values.map((option) {
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: _draft.sortBy == option,
                        onSelected: (_) {
                          setState(() => _draft = _draft.copyWith(sortBy: option));
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Group results by Block / Zone'),
                    subtitle: Text(
                      'Shows residents organized under Senjerimalai blocks',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    value: _draft.groupByBlock,
                    onChanged: (value) {
                      setState(() => _draft = _draft.copyWith(groupByBlock: value));
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Block / Zone',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All Blocks'),
                        selected: _draft.block == null,
                        onSelected: (_) {
                          setState(() => _draft = _draft.copyWith(clearBlock: true));
                        },
                      ),
                      ...widget.availableBlocks.map((block) {
                        return ChoiceChip(
                          label: Text(block),
                          selected: _draft.block == block,
                          onSelected: (selected) {
                            setState(() {
                              _draft = selected
                                  ? _draft.copyWith(block: block)
                                  : _draft.copyWith(clearBlock: true);
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Residency Type',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Any'),
                        selected: _draft.residencyType == null,
                        onSelected: (_) {
                          setState(
                            () => _draft =
                                _draft.copyWith(clearResidencyType: true),
                          );
                        },
                      ),
                      ...AppConstants.residencyTypes.map((type) {
                        return ChoiceChip(
                          label: Text(type),
                          selected: _draft.residencyType == type,
                          onSelected: (selected) {
                            setState(() {
                              _draft = selected
                                  ? _draft.copyWith(residencyType: type)
                                  : _draft.copyWith(clearResidencyType: true);
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Community Role',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Any'),
                        selected: _draft.role == null,
                        onSelected: (_) {
                          setState(() => _draft = _draft.copyWith(clearRole: true));
                        },
                      ),
                      ...AppConstants.memberRoles.map((role) {
                        return ChoiceChip(
                          label: Text(role),
                          selected: _draft.role == role,
                          onSelected: (selected) {
                            setState(() {
                              _draft = selected
                                  ? _draft.copyWith(role: role)
                                  : _draft.copyWith(clearRole: true);
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Blood Group',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Any'),
                        selected: _draft.bloodGroup == null,
                        onSelected: (_) {
                          setState(
                            () => _draft = _draft.copyWith(clearBloodGroup: true),
                          );
                        },
                      ),
                      ...AppConstants.bloodGroups.map((group) {
                        return ChoiceChip(
                          label: Text(group),
                          selected: _draft.bloodGroup == group,
                          onSelected: (selected) {
                            setState(() {
                              _draft = selected
                                  ? _draft.copyWith(bloodGroup: group)
                                  : _draft.copyWith(clearBloodGroup: true);
                            });
                          },
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Quick Flags',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Verified only'),
                        selected: _draft.verifiedOnly,
                        onSelected: (selected) {
                          setState(
                            () => _draft = _draft.copyWith(verifiedOnly: selected),
                          );
                        },
                      ),
                      FilterChip(
                        label: const Text('Favorites only'),
                        selected: _draft.favoritesOnly,
                        onSelected: (selected) {
                          setState(
                            () =>
                                _draft = _draft.copyWith(favoritesOnly: selected),
                          );
                        },
                      ),
                      FilterChip(
                        label: const Text('Committee members'),
                        selected: _draft.committeeOnly,
                        onSelected: (selected) {
                          setState(
                            () =>
                                _draft = _draft.copyWith(committeeOnly: selected),
                          );
                        },
                      ),
                      FilterChip(
                        label: const Text('Active residents'),
                        selected: _draft.activeOnly,
                        onSelected: (selected) {
                          setState(
                            () => _draft = _draft.copyWith(activeOnly: selected),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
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
                      onPressed: () => Navigator.of(context).pop(_draft),
                      icon: const Icon(Icons.check),
                      label: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
