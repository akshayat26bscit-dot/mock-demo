import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/brand_logo.dart';
import '../widgets/fixed_location_banner.dart';

class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({
    super.key,
    required this.authController,
    required this.communityController,
  });

  final AuthController authController;
  final CommunityController communityController;

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _loginIdController = TextEditingController();
  final _loginPassController = TextEditingController();

  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPhoneController = TextEditingController();
  final _regDoorController = TextEditingController();
  final _regPassController = TextEditingController();
  final _regConfirmPassController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscureLoginPass = true;
  bool _obscureRegPass = true;
  bool _obscureRegConfirm = true;
  bool _rememberSession = true;
  bool _requestCoordinator = false;
  bool _submitting = false;
  String _selectedBlock = AppConstants.blocks.first;
  String? _statusError;

  @override
  void dispose() {
    _loginIdController.dispose();
    _loginPassController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPhoneController.dispose();
    _regDoorController.dispose();
    _regPassController.dispose();
    _regConfirmPassController.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    if (_isRegisterMode == register) return;
    setState(() {
      _isRegisterMode = register;
      _statusError = null;
    });
  }

  void _fillQuickAccount(String email, String pass) {
    setState(() {
      _isRegisterMode = false;
      _loginIdController.text = email;
      _loginPassController.text = pass;
      _statusError = null;
    });
  }

  Future<void> _submitLogin() async {
    if (_submitting) return;
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _statusError = null;
    });

    final result = await widget.authController.login(
      identifier: _loginIdController.text,
      password: _loginPassController.text,
      rememberSession: _rememberSession,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (!result.success) {
        _statusError = result.error;
      }
    });
  }

  Future<void> _submitRegister() async {
    if (_submitting) return;
    if (!(_registerFormKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _statusError = null;
    });

    final cleanName = _regNameController.text.trim();
    final cleanEmail = _regEmailController.text.trim();
    final cleanPhone = _regPhoneController.text.trim();
    final cleanDoor = _regDoorController.text.trim().toUpperCase();

    final result = await widget.authController.register(
      fullName: cleanName,
      email: cleanEmail,
      phone: cleanPhone,
      block: _selectedBlock,
      doorNumber: cleanDoor,
      password: _regPassController.text,
      requestCoordinatorRole: _requestCoordinator,
      rememberSession: _rememberSession,
    );

    if (!result.success || result.user == null) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _statusError = result.error;
      });
      return;
    }

    // Create a linked directory record so newly registered residents can find
    // and update their own listing immediately inside Coimbatore-Senjerimalai.
    final residentId = widget.communityController.generateResidentId();
    final resident = Resident(
      id: residentId,
      fullName: cleanName,
      phone: cleanPhone,
      email: cleanEmail,
      block: _selectedBlock,
      doorNumber: cleanDoor,
      residencyType: _requestCoordinator ? 'Owner' : 'Family Member',
      role: 'Resident',
      familyCount: 1,
      isVerified: false,
      isActive: true,
      updatedAt: DateTime.now(),
    );
    await widget.communityController.addResident(resident);
    await widget.authController.updateLinkedResidentId(
      result.user!.id,
      residentId,
    );

    if (!mounted) return;
    setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          final formPanel = SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 40 : 18,
              vertical: isWide ? 36 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isWide) ...[
                      const _CompactBrandHeader(),
                      const SizedBox(height: 18),
                    ],
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppTheme.cardBorderColor(context),
                        ),
                        boxShadow: AppTheme.softShadow(context),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isRegisterMode
                                ? 'Create Resident Account'
                                : 'Welcome Back',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isRegisterMode
                                ? 'Register once to access and maintain the community directory.'
                                : 'Sign in to access your Senjerimalai community directory.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const FixedLocationBanner(
                            helperText:
                                'Fixed community location for login and registration.',
                          ),
                          const SizedBox(height: 16),
                          SegmentedButton<bool>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment<bool>(
                                value: false,
                                label: Text('Sign In'),
                                icon: Icon(Icons.login_rounded),
                              ),
                              ButtonSegment<bool>(
                                value: true,
                                label: Text('Register'),
                                icon: Icon(Icons.person_add_rounded),
                              ),
                            ],
                            selected: <bool>{_isRegisterMode},
                            onSelectionChanged: (sel) {
                              if (sel.isNotEmpty) _switchMode(sel.first);
                            },
                          ),
                          if (_statusError != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.emergencyRed
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.emergencyRed
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    size: 18,
                                    color: AppTheme.emergencyRed,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _statusError!,
                                      style: const TextStyle(
                                        color: AppTheme.emergencyRed,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (_isRegisterMode)
                            _buildRegisterForm()
                          else
                            _buildLoginForm(),
                        ],
                      ),
                    ),
                    if (!_isRegisterMode) ...[
                      const SizedBox(height: 16),
                      _QuickAccessRoleCard(onSelect: _fillQuickAccount),
                    ],
                  ],
                ),
              ),
            ),
          );

          if (!isWide) {
            return SafeArea(child: formPanel);
          }

          return Row(
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroGradient(context),
                  ),
                  child: const SafeArea(child: _DesktopBrandHero()),
                ),
              ),
              Expanded(
                flex: 6,
                child: SafeArea(child: formPanel),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _loginIdController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email or Mobile Number',
              hintText: 'e.g. resident@connecta-senjerimalai.example',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
            validator: Validators.loginIdentifier,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _loginPassController,
            obscureText: _obscureLoginPass,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submitLogin(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscureLoginPass ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureLoginPass = !_obscureLoginPass),
                icon: Icon(
                  _obscureLoginPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) =>
                (value ?? '').isEmpty ? 'Please enter your password.' : null,
          ),
          const SizedBox(height: 6),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Keep me signed in on this device',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            value: _rememberSession,
            onChanged: (val) => setState(() => _rememberSession = val ?? true),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _submitting ? null : _submitLogin,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.login_rounded),
            label: Text(_submitting ? 'Signing in...' : 'Sign In'),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _regNameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: Validators.fullName,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Email Address *',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: Validators.emailRequired,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPhoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Mobile Number *',
              hintText: '10-digit mobile number',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: (value) => Validators.mobileOrLandline(value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedBlock,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Block / Zone *',
              prefixIcon: Icon(Icons.apartment_outlined),
            ),
            items: AppConstants.blocks
                .map(
                  (block) => DropdownMenuItem<String>(
                    value: block,
                    child: Text(block, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedBlock = value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regDoorController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Door / Plot / Flat No. *',
              hintText: 'e.g. A-105',
              prefixIcon: Icon(Icons.door_front_door_outlined),
            ),
            validator: (value) => Validators.requiredText(value, 'door number'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPassController,
            obscureText: _obscureRegPass,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Password *',
              helperText: 'Min 8 chars with uppercase, lowercase & number',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscureRegPass ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureRegPass = !_obscureRegPass),
                icon: Icon(
                  _obscureRegPass
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: Validators.password,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirmPassController,
            obscureText: _obscureRegConfirm,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: 'Confirm Password *',
              prefixIcon: const Icon(Icons.verified_user_outlined),
              suffixIcon: IconButton(
                tooltip:
                    _obscureRegConfirm ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureRegConfirm = !_obscureRegConfirm),
                icon: Icon(
                  _obscureRegConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) =>
                Validators.confirmPassword(value, _regPassController.text),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Request Owner / Coordinator access',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Starts as Resident until an Administrator approves coordinator rights.',
              style: TextStyle(fontSize: 12),
            ),
            value: _requestCoordinator,
            onChanged: (value) => setState(() => _requestCoordinator = value),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: _submitting ? null : _submitRegister,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.person_add_rounded),
            label: Text(_submitting ? 'Creating account...' : 'Create Account'),
          ),
        ],
      ),
    );
  }
}

class _CompactBrandHeader extends StatelessWidget {
  const _CompactBrandHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient(context),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Row(
        children: [
          BrandLogo(size: 50, onDarkBackground: true),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Role-based directory portal',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopBrandHero extends StatelessWidget {
  const _DesktopBrandHero();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(42),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const BrandLogo(size: 64, onDarkBackground: true),
          const SizedBox(height: 22),
          const Text(
            AppConstants.appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              letterSpacing: -0.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            AppConstants.communityName,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          const FixedLocationBanner(compact: true, onDarkBackground: true),
          const SizedBox(height: 30),
          const _RoleHighlightRow(
            icon: Icons.person_rounded,
            title: 'Residents',
            subtitle: 'Search directory, copy contacts & update own profile',
          ),
          const SizedBox(height: 14),
          const _RoleHighlightRow(
            icon: Icons.groups_rounded,
            title: 'Owners / Coordinators',
            subtitle: 'Add, edit, verify entries & manage essential services',
          ),
          const SizedBox(height: 14),
          const _RoleHighlightRow(
            icon: Icons.admin_panel_settings_rounded,
            title: 'Administrators',
            subtitle: 'Full directory governance, backups & role approvals',
          ),
        ],
      ),
    );
  }
}

class _RoleHighlightRow extends StatelessWidget {
  const _RoleHighlightRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAccessRoleCard extends StatelessWidget {
  const _QuickAccessRoleCard({required this.onSelect});

  final void Function(String email, String pass) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.cardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                'Quick-Fill Local Role Accounts',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.person_rounded, size: 16),
                label: const Text('Resident'),
                onPressed: () => onSelect(
                  'resident@connecta-senjerimalai.example',
                  'Resident@123',
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.groups_rounded, size: 16),
                label: const Text('Owner / Coord'),
                onPressed: () => onSelect(
                  'owner@connecta-senjerimalai.example',
                  'Owner@123',
                ),
              ),
              ActionChip(
                avatar: const Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 16,
                ),
                label: const Text('Admin'),
                onPressed: () => onSelect(
                  'admin@connecta-senjerimalai.example',
                  'Admin@123',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
