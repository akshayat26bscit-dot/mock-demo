import 'package:material_ui/material_ui.dart';

import '../models/flat_ownership.dart';
import '../utils/validators.dart';
import 'fixed_location_banner.dart';

class FlatOwnershipSheet extends StatefulWidget {
  const FlatOwnershipSheet({
    super.key,
    required this.record,
    required this.buildingLabel,
  });

  final FlatOwnershipRecord record;
  final String buildingLabel;

  static Future<FlatOwnershipRecord?> show(
    BuildContext context, {
    required FlatOwnershipRecord record,
    required String buildingLabel,
  }) {
    return showModalBottomSheet<FlatOwnershipRecord>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FlatOwnershipSheet(
        record: record,
        buildingLabel: buildingLabel,
      ),
    );
  }

  @override
  State<FlatOwnershipSheet> createState() => _FlatOwnershipSheetState();
}

class _FlatOwnershipSheetState extends State<FlatOwnershipSheet> {
  final _formKey = GlobalKey<FormState>();

  late FlatSaleStatus _status;
  late bool _detailsPending;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _ownerPhoneController;
  late final TextEditingController _ownerEmailController;
  late final TextEditingController _ownerAddressController;
  late final TextEditingController _purchaseDateController;
  late final TextEditingController _deedRefController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final record = widget.record;
    _status = record.isUnsold ? FlatSaleStatus.unsold : FlatSaleStatus.sold;
    _detailsPending = record.isSold && !record.hasOwnerDetails;
    _ownerNameController = TextEditingController(text: record.ownerName);
    _ownerPhoneController = TextEditingController(text: record.ownerPhone);
    _ownerEmailController = TextEditingController(text: record.ownerEmail);
    _ownerAddressController = TextEditingController(text: record.ownerAddress);
    _purchaseDateController = TextEditingController(text: record.purchaseDate);
    _deedRefController = TextEditingController(text: record.deedReference);
    _notesController = TextEditingController(text: record.notes);
  }

  @override
  void dispose() {
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _ownerEmailController.dispose();
    _ownerAddressController.dispose();
    _purchaseDateController.dispose();
    _deedRefController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isSold = _status == FlatSaleStatus.sold;
    final clearOwner = !isSold || _detailsPending;

    final updated = widget.record.copyWith(
      status: _status,
      ownerName: clearOwner ? '' : _ownerNameController.text.trim(),
      ownerPhone: clearOwner ? '' : _ownerPhoneController.text.trim(),
      ownerEmail: clearOwner ? '' : _ownerEmailController.text.trim(),
      ownerAddress: clearOwner ? '' : _ownerAddressController.text.trim(),
      purchaseDate: clearOwner ? '' : _purchaseDateController.text.trim(),
      deedReference: clearOwner ? '' : _deedRefController.text.trim(),
      notes: _notesController.text.trim(),
      updatedAt: DateTime.now(),
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isSold = _status == FlatSaleStatus.sold;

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
                'Flat ${widget.record.unitCode} · Ownership Details',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.buildingLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: FixedLocationBanner(compact: true),
              ),
              const SizedBox(height: 14),
              SegmentedButton<FlatSaleStatus>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<FlatSaleStatus>(
                    value: FlatSaleStatus.sold,
                    label: Text('Sold'),
                    icon: Icon(Icons.verified_rounded),
                  ),
                  ButtonSegment<FlatSaleStatus>(
                    value: FlatSaleStatus.unsold,
                    label: Text('Unsold'),
                    icon: Icon(Icons.meeting_room_outlined),
                  ),
                ],
                selected: <FlatSaleStatus>{_status},
                onSelectionChanged: (sel) {
                  if (sel.isEmpty) return;
                  setState(() {
                    _status = sel.first;
                    if (_status == FlatSaleStatus.unsold) {
                      _detailsPending = false;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              if (isSold) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Owner details pending',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Keep flat marked Sold while waiting for actual owner paperwork.',
                  ),
                  value: _detailsPending,
                  onChanged: (val) => setState(() => _detailsPending = val),
                ),
                if (!_detailsPending) ...[
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _ownerNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Actual Owner Full Name *',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (val) {
                      if (!isSold || _detailsPending) return null;
                      return Validators.fullName(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerPhoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Owner Phone Number (optional)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (val) {
                      if (!isSold || _detailsPending) return null;
                      return Validators.mobileOrLandline(val, required: false);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerEmailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Owner Email (optional)',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (val) {
                      if (!isSold || _detailsPending) return null;
                      return Validators.email(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerAddressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Owner Correspondence Address (optional)',
                      prefixIcon: Icon(Icons.home_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _purchaseDateController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Purchase / Registration Date (optional)',
                      hintText: 'e.g. 2026-08-15',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _deedRefController,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Deed / Allotment Reference (optional)',
                      prefixIcon: Icon(Icons.description_outlined),
                    ),
                  ),
                ],
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'This flat is marked Unsold. Switch to Sold anytime to enter buyer and owner details.',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Admin Notes (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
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
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Save Record'),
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
