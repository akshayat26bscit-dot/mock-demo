import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../models/resident.dart';
import '../providers/community_controller.dart';
import '../utils/validators.dart';

class ResidentFormScreen extends StatefulWidget {
  const ResidentFormScreen({
    super.key,
    required this.controller,
    this.existing,
  });

  final CommunityController controller;
  final Resident? existing;

  @override
  State<ResidentFormScreen> createState() => _ResidentFormScreenState();
}

class _ResidentFormScreenState extends State<ResidentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _altPhoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _doorController;
  late final TextEditingController _occupationController;
  late final TextEditingController _familyCountController;
  late final TextEditingController _vehicleController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;
  late final TextEditingController _notesController;

  late String _block;
  late String _residencyType;
  late String _role;
  late String _bloodGroup;
  late bool _isVerified;
  late bool _isActive;
  late bool _isFavorite;
  late List<String> _blockOptions;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.fullName ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _altPhoneController = TextEditingController(text: existing?.altPhone ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _doorController = TextEditingController(text: existing?.doorNumber ?? '');
    _occupationController =
        TextEditingController(text: existing?.occupation ?? '');
    _familyCountController = TextEditingController(
      text: (existing?.familyCount ?? 1).toString(),
    );
    _vehicleController =
        TextEditingController(text: existing?.vehicleNumber ?? '');
    _emergencyNameController =
        TextEditingController(text: existing?.emergencyContactName ?? '');
    _emergencyPhoneController =
        TextEditingController(text: existing?.emergencyContactPhone ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _blockOptions = widget.controller.availableBlocks;
    _block = existing?.block ?? _blockOptions.first;
    if (!_blockOptions.contains(_block)) {
      _blockOptions = <String>[..._blockOptions, _block];
    }

    _residencyType = existing != null &&
            AppConstants.residencyTypes.contains(existing.residencyType)
        ? existing.residencyType
        : AppConstants.residencyTypes.first;
    _role = existing != null && AppConstants.memberRoles.contains(existing.role)
        ? existing.role
        : AppConstants.memberRoles.first;
    _bloodGroup = existing != null &&
            AppConstants.bloodGroups.contains(existing.bloodGroup)
        ? existing.bloodGroup
        : '';
    _isVerified = existing?.isVerified ?? false;
    _isActive = existing?.isActive ?? true;
    _isFavorite = existing?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _emailController.dispose();
    _doorController.dispose();
    _occupationController.dispose();
    _familyCountController.dispose();
    _vehicleController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before saving.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final familyCount = int.tryParse(_familyCountController.text.trim()) ?? 1;

    final resident = Resident(
      id: widget.existing?.id ?? widget.controller.generateResidentId(),
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      altPhone: _altPhoneController.text.trim(),
      email: _emailController.text.trim(),
      block: _block,
      doorNumber: _doorController.text.trim().toUpperCase(),
      residencyType: _residencyType,
      role: _role,
      occupation: _occupationController.text.trim(),
      bloodGroup: _bloodGroup,
      familyCount: familyCount < 1 ? 1 : familyCount,
      vehicleNumber: _vehicleController.text.trim().toUpperCase(),
      emergencyContactName: _emergencyNameController.text.trim(),
      emergencyContactPhone: _emergencyPhoneController.text.trim(),
      notes: _notesController.text.trim(),
      isVerified: _isVerified,
      isActive: _isActive,
      isFavorite: _isFavorite,
      updatedAt: DateTime.now(),
    );

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (_isEditing) {
      await widget.controller.updateResident(resident);
      messenger.showSnackBar(
        SnackBar(content: Text('Updated ${resident.fullName}')),
      );
    } else {
      await widget.controller.addResident(resident);
      messenger.showSnackBar(
        SnackBar(content: Text('Added ${resident.fullName} to directory')),
      );
    }

    if (!mounted) return;
    navigator.pop(resident);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Update Resident' : 'Add Resident'),
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                children: [
                  _FormSectionCard(
                    title: 'Basic Information',
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: Validators.fullName,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Primary Phone *',
                          hintText: 'e.g. 90000 10015',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (value) =>
                            Validators.mobileOrLandline(value),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _altPhoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Alternate / Intercom (optional)',
                          prefixIcon: Icon(Icons.phone_in_talk_outlined),
                        ),
                        validator: (value) =>
                            Validators.phone(value, required: false),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email Address (optional)',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: Validators.email,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSectionCard(
                    title: 'Unit & Community Role',
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _block,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Block / Zone *',
                          prefixIcon: Icon(Icons.apartment_outlined),
                        ),
                        items: _blockOptions
                            .map(
                              (block) => DropdownMenuItem<String>(
                                value: block,
                                child: Text(
                                  block,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _block = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _doorController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Door / Plot / Flat Number *',
                          hintText: 'e.g. A-105',
                          prefixIcon: Icon(Icons.door_front_door_outlined),
                        ),
                        validator: (value) =>
                            Validators.requiredText(value, 'door number'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _residencyType,
                        decoration: const InputDecoration(
                          labelText: 'Residency Type *',
                          prefixIcon: Icon(Icons.home_work_outlined),
                        ),
                        items: AppConstants.residencyTypes
                            .map(
                              (type) => DropdownMenuItem<String>(
                                value: type,
                                child: Text(type),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _residencyType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _role,
                        decoration: const InputDecoration(
                          labelText: 'Community Role *',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        items: AppConstants.memberRoles
                            .map(
                              (role) => DropdownMenuItem<String>(
                                value: role,
                                child: Text(role),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _role = value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSectionCard(
                    title: 'Household Details',
                    children: [
                      TextFormField(
                        controller: _familyCountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Family Members Count *',
                          prefixIcon: Icon(Icons.people_outline),
                        ),
                        validator: Validators.familyCount,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _bloodGroup,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Blood Group (optional)',
                          prefixIcon: Icon(Icons.bloodtype_outlined),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('Not specified'),
                          ),
                          ...AppConstants.bloodGroups.map(
                            (group) => DropdownMenuItem<String>(
                              value: group,
                              child: Text(group),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _bloodGroup = value ?? '');
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _occupationController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Occupation / Profession (optional)',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _vehicleController,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Vehicle Number (optional)',
                          hintText: 'e.g. TN 37 AB 1234',
                          prefixIcon: Icon(Icons.directions_car_outlined),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSectionCard(
                    title: 'Emergency Contact',
                    children: [
                      TextFormField(
                        controller: _emergencyNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Contact Person Name (optional)',
                          prefixIcon: Icon(Icons.health_and_safety_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emergencyPhoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Emergency Phone (optional)',
                          prefixIcon: Icon(Icons.emergency_outlined),
                        ),
                        validator: (value) =>
                            Validators.phone(value, required: false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _FormSectionCard(
                    title: 'Notes & Record Status',
                    children: [
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText:
                              'Preferred call hours, caretaker notes, committee duties...',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Verified record'),
                        subtitle: const Text('Details confirmed with resident'),
                        value: _isVerified,
                        onChanged: (value) =>
                            setState(() => _isVerified = value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Active resident'),
                        value: _isActive,
                        onChanged: (value) => setState(() => _isActive = value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Pin to favorites'),
                        value: _isFavorite,
                        onChanged: (value) =>
                            setState(() => _isFavorite = value),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isEditing ? 'Update Resident Record' : 'Add to Directory',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
