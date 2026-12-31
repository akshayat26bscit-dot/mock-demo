import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/rental_house.dart';
import '../utils/validators.dart';
import 'fixed_location_banner.dart';

class RentalHouseSheet extends StatefulWidget {
  const RentalHouseSheet({super.key, required this.house});

  final RentalHouse house;

  static Future<RentalHouse?> show(
    BuildContext context, {
    required RentalHouse house,
  }) {
    return showModalBottomSheet<RentalHouse>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => RentalHouseSheet(house: house),
    );
  }

  @override
  State<RentalHouseSheet> createState() => _RentalHouseSheetState();
}

class _RentalHouseSheetState extends State<RentalHouseSheet> {
  final _formKey = GlobalKey<FormState>();

  late RentalHouseStatus _status;
  late bool _detailsPending;
  late final TextEditingController _tenantNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _familyCountController;
  late final TextEditingController _leaseStartController;
  late final TextEditingController _monthlyRentController;
  late final TextEditingController _depositController;
  late final TextEditingController _emergencyController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final h = widget.house;
    _status = h.status;
    _detailsPending = h.isOccupied && !h.hasFamilyDetails;
    _tenantNameController = TextEditingController(text: h.tenantName);
    _phoneController = TextEditingController(text: h.phone);
    _emailController = TextEditingController(text: h.email);
    _familyCountController = TextEditingController(
      text: h.familyCount > 0 ? '${h.familyCount}' : '1',
    );
    _leaseStartController = TextEditingController(text: h.leaseStartDate);
    _monthlyRentController = TextEditingController(text: h.monthlyRent);
    _depositController = TextEditingController(text: h.securityDeposit);
    _emergencyController = TextEditingController(text: h.emergencyContact);
    _notesController = TextEditingController(text: h.notes);
  }

  @override
  void dispose() {
    _tenantNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _familyCountController.dispose();
    _leaseStartController.dispose();
    _monthlyRentController.dispose();
    _depositController.dispose();
    _emergencyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isOccupied = _status == RentalHouseStatus.occupied;
    final clearFamily = !isOccupied || _detailsPending;
    final famCount =
        clearFamily ? 0 : (int.tryParse(_familyCountController.text.trim()) ?? 1);

    final updated = widget.house.copyWith(
      status: _status,
      tenantName: clearFamily ? '' : _tenantNameController.text.trim(),
      phone: clearFamily ? '' : _phoneController.text.trim(),
      email: clearFamily ? '' : _emailController.text.trim(),
      familyCount: famCount,
      leaseStartDate: clearFamily ? '' : _leaseStartController.text.trim(),
      monthlyRent: clearFamily ? '' : _monthlyRentController.text.trim(),
      securityDeposit: clearFamily ? '' : _depositController.text.trim(),
      emergencyContact: clearFamily ? '' : _emergencyController.text.trim(),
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
    final isOccupied = _status == RentalHouseStatus.occupied;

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
                '${RentalHouse.buildingName} · ${widget.house.houseCode}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${widget.house.displayTitle} — Manage occupancy & rented family record',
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
              SegmentedButton<RentalHouseStatus>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<RentalHouseStatus>(
                    value: RentalHouseStatus.occupied,
                    label: Text('Occupied'),
                    icon: Icon(Icons.family_restroom_rounded),
                  ),
                  ButtonSegment<RentalHouseStatus>(
                    value: RentalHouseStatus.vacant,
                    label: Text('Vacant'),
                    icon: Icon(Icons.meeting_room_outlined),
                  ),
                ],
                selected: <RentalHouseStatus>{_status},
                onSelectionChanged: (sel) {
                  if (sel.isEmpty) return;
                  setState(() {
                    _status = sel.first;
                    if (_status == RentalHouseStatus.vacant) {
                      _detailsPending = false;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              if (isOccupied) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Family details pending',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Keep house marked Occupied while collecting tenant family details.',
                  ),
                  value: _detailsPending,
                  onChanged: (val) => setState(() => _detailsPending = val),
                ),
                if (!_detailsPending) ...[
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _tenantNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Family Head / Tenant Name *',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (val) {
                      if (!isOccupied || _detailsPending) return null;
                      return Validators.fullName(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Contact Phone (optional)',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (val) {
                      if (!isOccupied || _detailsPending) return null;
                      return Validators.mobileOrLandline(val, required: false);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email (optional)',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (val) {
                      if (!isOccupied || _detailsPending) return null;
                      return Validators.email(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _familyCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Family Members Count *',
                      prefixIcon: Icon(Icons.people_outline_rounded),
                    ),
                    validator: (val) {
                      if (!isOccupied || _detailsPending) return null;
                      return Validators.familyCount(val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _leaseStartController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Lease Start Date (optional)',
                      hintText: 'e.g. 2026-06-01',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _monthlyRentController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Monthly Rent (optional)',
                      hintText: 'e.g. Rs. 8,500',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _depositController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Security Deposit (optional)',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emergencyController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Emergency Contact (optional)',
                      prefixIcon: Icon(Icons.emergency_outlined),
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
                    'This rental house is marked Vacant. Switch to Occupied anytime to add a rented family record.',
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
                      label: const Text('Save House'),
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
