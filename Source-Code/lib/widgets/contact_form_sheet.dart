import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/community_contact.dart';
import '../utils/validators.dart';
import 'fixed_location_banner.dart';

class ContactFormSheet extends StatefulWidget {
  const ContactFormSheet({
    super.key,
    required this.contactId,
    this.existing,
    this.initialCategory,
  });

  final String contactId;
  final CommunityContact? existing;
  final String? initialCategory;

  static Future<CommunityContact?> show(
    BuildContext context, {
    required String contactId,
    CommunityContact? existing,
    String? initialCategory,
  }) {
    return showModalBottomSheet<CommunityContact>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ContactFormSheet(
        contactId: contactId,
        existing: existing,
        initialCategory: initialCategory,
      ),
    );
  }

  @override
  State<ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends State<ContactFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _phoneController;
  late final TextEditingController _altPhoneController;
  late final TextEditingController _availabilityController;
  late final TextEditingController _locationController;
  late final TextEditingController _serviceAreaController;
  late final TextEditingController _profileBioController;
  late String _category;
  late bool _isEmergency;
  late bool _isVerified;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _roleController = TextEditingController(text: existing?.roleOrService ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _altPhoneController =
        TextEditingController(text: existing?.alternatePhone ?? '');
    _availabilityController = TextEditingController(
      text: existing?.availability ?? 'Daily, 9 AM - 6 PM',
    );
    _locationController =
        TextEditingController(text: existing?.locationNote ?? '');
    _serviceAreaController = TextEditingController(
      text: existing?.serviceArea ?? 'Buildings 1-3 & Rental Building',
    );
    _profileBioController =
        TextEditingController(text: existing?.profileBio ?? '');
    _category = existing?.category ??
        widget.initialCategory ??
        AppConstants.contactCategories.first;
    _isEmergency = existing?.isEmergency ?? (_category == 'Security');
    _isVerified = existing?.isVerified ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _availabilityController.dispose();
    _locationController.dispose();
    _serviceAreaController.dispose();
    _profileBioController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final phone = _phoneController.text.trim();
    final canVerify = Validators.verifiedProviderPhone(phone) == null;
    final verified = _isVerified && canVerify;
    final contact = CommunityContact(
      id: widget.existing?.id ?? widget.contactId,
      name: _nameController.text.trim(),
      category: _category,
      roleOrService: _roleController.text.trim(),
      phone: phone,
      alternatePhone: _altPhoneController.text.trim(),
      availability: _availabilityController.text.trim(),
      locationNote: _locationController.text.trim(),
      serviceArea: _serviceAreaController.text.trim(),
      profileBio: _profileBioController.text.trim(),
      isEmergency: _isEmergency || _category == 'Security',
      isVerified: verified,
      isFictional: verified ? false : (widget.existing?.isFictional ?? false),
    );
    Navigator.of(context).pop(contact);
  }

  @override
  Widget build(BuildContext context) {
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
                isEditing ? 'Edit Contact' : 'Add Essential Contact',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: FixedLocationBanner(compact: true),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Contact / Service Name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    Validators.requiredText(value, 'contact name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: AppConstants.contactCategories.contains(_category)
                    ? _category
                    : AppConstants.contactCategories.first,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: AppConstants.contactCategories
                    .map(
                      (cat) => DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _category = value;
                    if (value == 'Security') _isEmergency = true;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _roleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Role / Service Description *',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                validator: (value) =>
                    Validators.requiredText(value, 'role or service'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: _isVerified
                      ? 'Verified Provider Phone *'
                      : 'Primary Phone (optional if pending)',
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                validator: (value) => _isVerified
                    ? Validators.verifiedProviderPhone(value)
                    : Validators.phone(value, required: false),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _altPhoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Alternate Phone (optional)',
                  prefixIcon: Icon(Icons.phone_in_talk_outlined),
                ),
                validator: (value) {
                  final trimmed = (value ?? '').trim();
                  if (trimmed.isEmpty) return null;
                  if (_isVerified) {
                    return Validators.verifiedProviderPhone(trimmed);
                  }
                  return Validators.phone(trimmed, required: false);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _availabilityController,
                decoration: const InputDecoration(
                  labelText: 'Availability Hours',
                  prefixIcon: Icon(Icons.schedule_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Landmark inside Senjerimalai (optional)',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _serviceAreaController,
                decoration: const InputDecoration(
                  labelText: 'Service Area',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _profileBioController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Profile Details / Specialties',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Verified real provider contact'),
                subtitle: const Text(
                  'Requires a real 10-13 digit number (not 00000 placeholder) and enables Call Now for residents',
                ),
                value: _isVerified,
                onChanged: (val) {
                  setState(() => _isVerified = val);
                  _formKey.currentState?.validate();
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pin as priority / security contact'),
                subtitle: const Text('Shows at the top of the services list'),
                value: _isEmergency || _category == 'Security',
                onChanged: _category == 'Security'
                    ? null
                    : (val) => setState(() => _isEmergency = val),
              ),
              const SizedBox(height: 12),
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
                      icon: const Icon(Icons.save_outlined),
                      label: Text(isEditing ? 'Update' : 'Save Contact'),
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
