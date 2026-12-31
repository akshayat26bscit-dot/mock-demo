import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'models/apartment_structure.dart';
import 'providers/auth_controller.dart';
import 'providers/community_controller.dart';
import 'routes/app_routes.dart';
import 'screens/apartments_screen.dart';
import 'screens/auth_gate_screen.dart';
import 'screens/community_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/directory_screen.dart';
import 'screens/welcome_tutorial_screen.dart';
import 'theme/app_theme.dart';
import 'utils/formatters.dart';
import 'widgets/brand_logo.dart';

class ConnectaCommunityApp extends StatefulWidget {
  const ConnectaCommunityApp({
    super.key,
    this.controller,
    this.authController,
  });

  final CommunityController? controller;
  final AuthController? authController;

  @override
  State<ConnectaCommunityApp> createState() => _ConnectaCommunityAppState();
}

class _ConnectaCommunityAppState extends State<ConnectaCommunityApp> {
  late final CommunityController _controller;
  late final AuthController _authController;
  late final bool _ownsController;
  late final bool _ownsAuthController;
  int _selectedIndex = 0;
  String? _selectedBuildingCode;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownsAuthController = widget.authController == null;
    _controller = widget.controller ?? CommunityController();
    _authController = widget.authController ?? AuthController();
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
    if (!_authController.isLoaded) {
      _authController.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    if (_ownsAuthController) _authController.dispose();
    super.dispose();
  }

  void _openDirectoryBlock(String block) {
    _controller.clearFilters();
    _controller.filterByBlock(block);
    setState(() => _selectedIndex = 2);
  }

  void _openApartments({String? buildingCode}) {
    setState(() {
      _selectedBuildingCode = buildingCode;
      _selectedIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[_controller, _authController]),
      builder: (context, _) {
        final ready = _controller.isLoaded && _authController.isLoaded;
        final signedIn = _authController.isSignedIn;

        final pages = <Widget>[
          DashboardScreen(
            controller: _controller,
            authController: _authController,
            onOpenApartments: (code) => _openApartments(buildingCode: code),
            onOpenDirectory: () => setState(() => _selectedIndex = 2),
            onOpenContacts: () => setState(() => _selectedIndex = 3),
          ),
          ApartmentsScreen(
            controller: _controller,
            authController: _authController,
            initialBuildingCode: _selectedBuildingCode,
          ),
          DirectoryScreen(
            controller: _controller,
            authController: _authController,
          ),
          ContactsScreen(
            controller: _controller,
            authController: _authController,
          ),
          CommunityScreen(
            controller: _controller,
            authController: _authController,
            onOpenDirectoryBlock: _openDirectoryBlock,
          ),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: !ready
              ? const _StartupLoadingView()
              : !_controller.tutorialCompleted
                  ? WelcomeTutorialScreen(
                      onFinish: _controller.completeTutorial,
                    )
                  : !signedIn
                      ? AuthGateScreen(
                          authController: _authController,
                          communityController: _controller,
                        )
                      : LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        if (width >= AppConstants.desktopBreakpoint) {
                          return _DesktopSidebarShell(
                            controller: _controller,
                            authController: _authController,
                            selectedIndex: _selectedIndex,
                            onSelect: (index) =>
                                setState(() => _selectedIndex = index),
                            pages: pages,
                          );
                        }

                        if (width >= AppConstants.tabletBreakpoint) {
                          return Builder(
                            builder: (appContext) {
                              return Scaffold(
                                body: Row(
                                  children: [
                                    NavigationRail(
                                      selectedIndex: _selectedIndex,
                                      onDestinationSelected: (index) =>
                                          setState(() => _selectedIndex = index),
                                      labelType: NavigationRailLabelType.all,
                                      leading: const Padding(
                                        padding:
                                            EdgeInsets.only(top: 14, bottom: 10),
                                        child: BrandLogo(size: 40),
                                      ),
                                      destinations: const [
                                        NavigationRailDestination(
                                          icon: Icon(Icons.home_outlined),
                                          selectedIcon:
                                              Icon(Icons.home_rounded),
                                          label: Text('Home'),
                                        ),
                                        NavigationRailDestination(
                                          icon: Icon(Icons.apartment_outlined),
                                          selectedIcon:
                                              Icon(Icons.apartment_rounded),
                                          label: Text('Flats'),
                                        ),
                                        NavigationRailDestination(
                                          icon: Icon(Icons.contacts_outlined),
                                          selectedIcon:
                                              Icon(Icons.contacts_rounded),
                                          label: Text('Directory'),
                                        ),
                                        NavigationRailDestination(
                                          icon: Icon(Icons.call_outlined),
                                          selectedIcon:
                                              Icon(Icons.call_rounded),
                                          label: Text('Contacts'),
                                        ),
                                        NavigationRailDestination(
                                          icon: Icon(Icons.tune_outlined),
                                          selectedIcon:
                                              Icon(Icons.tune_rounded),
                                          label: Text('Community'),
                                        ),
                                      ],
                                    ),
                                    VerticalDivider(
                                      width: 1,
                                      color:
                                          AppTheme.cardBorderColor(appContext),
                                    ),
                                    Expanded(
                                      child: IndexedStack(
                                        index: _selectedIndex,
                                        children: pages,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }

                        return Builder(
                          builder: (appContext) {
                            return Scaffold(
                              body: IndexedStack(
                                index: _selectedIndex,
                                children: pages,
                              ),
                              bottomNavigationBar: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color:
                                          AppTheme.cardBorderColor(appContext),
                                    ),
                                  ),
                                ),
                                child: NavigationBar(
                                  selectedIndex: _selectedIndex,
                                  onDestinationSelected: (index) =>
                                      setState(() => _selectedIndex = index),
                                  destinations: const [
                                    NavigationDestination(
                                      icon: Icon(Icons.home_outlined),
                                      selectedIcon: Icon(Icons.home_rounded),
                                      label: 'Home',
                                    ),
                                    NavigationDestination(
                                      icon: Icon(Icons.apartment_outlined),
                                      selectedIcon:
                                          Icon(Icons.apartment_rounded),
                                      label: 'Flats',
                                    ),
                                    NavigationDestination(
                                      icon: Icon(Icons.contacts_outlined),
                                      selectedIcon:
                                          Icon(Icons.contacts_rounded),
                                      label: 'Directory',
                                    ),
                                    NavigationDestination(
                                      icon: Icon(Icons.call_outlined),
                                      selectedIcon: Icon(Icons.call_rounded),
                                      label: 'Contacts',
                                    ),
                                    NavigationDestination(
                                      icon: Icon(Icons.tune_outlined),
                                      selectedIcon: Icon(Icons.tune_rounded),
                                      label: 'Community',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
        );
      },
    );
  }
}

class _DesktopSidebarShell extends StatelessWidget {
  const _DesktopSidebarShell({
    required this.controller,
    required this.authController,
    required this.selectedIndex,
    required this.onSelect,
    required this.pages,
  });

  final CommunityController controller;
  final AuthController authController;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final user = authController.currentUser;
    final items = <(IconData, IconData, String, String?)>[
      (Icons.home_outlined, Icons.home_rounded, 'Home', null),
      (
        Icons.apartment_outlined,
        Icons.apartment_rounded,
        'Flats',
        '${ApartmentStructure.totalFlats}',
      ),
      (
        Icons.contacts_outlined,
        Icons.contacts_rounded,
        'Directory',
        '${controller.officialDirectoryEntries.length}',
      ),
      (
        Icons.call_outlined,
        Icons.call_rounded,
        'Contacts',
        '${controller.contacts.length}',
      ),
      (Icons.tune_outlined, Icons.tune_rounded, 'Community', null),
    ];

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 248,
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(
                right: BorderSide(color: AppTheme.cardBorderColor(context)),
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                    child: Row(
                      children: [
                        const BrandLogo(size: 42),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appShortName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Senjerimalai',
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
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: List<Widget>.generate(items.length, (index) {
                        final item = items[index];
                        final selected = selectedIndex == index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            color: selected
                                ? colors.primaryContainer
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onSelect(index),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      selected ? item.$2 : item.$1,
                                      color: selected
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        item.$3,
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          fontWeight: selected
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: selected
                                              ? colors.onPrimaryContainer
                                              : colors.onSurface,
                                        ),
                                      ),
                                    ),
                                    if (item.$4 != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? colors.primary
                                              : colors.surfaceContainerHighest,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          item.$4!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: OutlinedButton.icon(
                      onPressed: () => AppRoutes.openHowItWorks(
                        context,
                        controller: controller,
                        authController: authController,
                      ),
                      icon: const Icon(Icons.help_outline_rounded, size: 18),
                      label: const Text('How It Works'),
                    ),
                  ),
                  if (user != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.cardBorderColor(context),
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 17,
                              backgroundColor: colors.primary,
                              foregroundColor: Colors.white,
                              child: Text(
                                Formatters.initials(user.fullName),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    user.role.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Sign out',
                              visualDensity: VisualDensity.compact,
                              onPressed: authController.logout,
                              icon: Icon(
                                Icons.logout_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient(context),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lock_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Offline Ready',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Coimbatore-Senjerimalai directory stored locally.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartupLoadingView extends StatelessWidget {
  const _StartupLoadingView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: AppTheme.heroGradient(context)),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandLogo(size: 68, onDarkBackground: true),
              SizedBox(height: 16),
              Text(
                AppConstants.appName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 6),
              Text(
                AppConstants.location,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
