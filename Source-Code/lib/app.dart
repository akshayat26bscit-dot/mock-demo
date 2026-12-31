import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/community_controller.dart';
import 'screens/community_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/directory_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_logo.dart';

class ConnectaCommunityApp extends StatefulWidget {
  const ConnectaCommunityApp({super.key, this.controller});

  final CommunityController? controller;

  @override
  State<ConnectaCommunityApp> createState() => _ConnectaCommunityAppState();
}

class _ConnectaCommunityAppState extends State<ConnectaCommunityApp> {
  late final CommunityController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? CommunityController();
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openDirectoryBlock(String block) {
    _controller.clearFilters();
    _controller.filterByBlock(block);
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(
        controller: _controller,
        onOpenDirectory: () => setState(() => _selectedIndex = 1),
        onOpenContacts: () => setState(() => _selectedIndex = 2),
      ),
      DirectoryScreen(controller: _controller),
      ContactsScreen(controller: _controller),
      CommunityScreen(
        controller: _controller,
        onOpenDirectoryBlock: _openDirectoryBlock,
      ),
    ];

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: !_controller.isLoaded
              ? const _StartupLoadingView()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    if (width >= AppConstants.desktopBreakpoint) {
                      return _DesktopSidebarShell(
                        controller: _controller,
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
                                    padding: EdgeInsets.only(top: 14, bottom: 10),
                                    child: BrandLogo(size: 40),
                                  ),
                                  destinations: const [
                                    NavigationRailDestination(
                                      icon: Icon(Icons.home_outlined),
                                      selectedIcon: Icon(Icons.home_rounded),
                                      label: Text('Home'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.contacts_outlined),
                                      selectedIcon: Icon(Icons.contacts_rounded),
                                      label: Text('Directory'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.call_outlined),
                                      selectedIcon: Icon(Icons.call_rounded),
                                      label: Text('Contacts'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.tune_outlined),
                                      selectedIcon: Icon(Icons.tune_rounded),
                                      label: Text('Community'),
                                    ),
                                  ],
                                ),
                                VerticalDivider(
                                  width: 1,
                                  color: AppTheme.cardBorderColor(appContext),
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
                                  color: AppTheme.cardBorderColor(appContext),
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
                                  icon: Icon(Icons.contacts_outlined),
                                  selectedIcon: Icon(Icons.contacts_rounded),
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
    required this.selectedIndex,
    required this.onSelect,
    required this.pages,
  });

  final CommunityController controller;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<Widget> pages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = <(IconData, IconData, String, String?)>[
      (Icons.home_outlined, Icons.home_rounded, 'Home', null),
      (
        Icons.contacts_outlined,
        Icons.contacts_rounded,
        'Directory',
        '${controller.totalResidents}',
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
                    padding: const EdgeInsets.all(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: AppTheme.heroGradient(context),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.offline_pin_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Offline Ready',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Coimbatore - Senjerimalai directory stored locally on device.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                              height: 1.35,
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
