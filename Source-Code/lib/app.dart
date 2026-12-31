import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/community_controller.dart';
import 'screens/community_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/directory_screen.dart';
import 'theme/app_theme.dart';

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
                    final useRail =
                        constraints.maxWidth >= AppConstants.tabletBreakpoint;

                    if (useRail) {
                      return Builder(
                        builder: (appContext) {
                          final colors = Theme.of(appContext).colorScheme;
                          return Scaffold(
                            body: Row(
                              children: [
                                NavigationRail(
                                  selectedIndex: _selectedIndex,
                                  onDestinationSelected: (index) =>
                                      setState(() => _selectedIndex = index),
                                  labelType: NavigationRailLabelType.all,
                                  leading: Padding(
                                    padding: const EdgeInsets.only(
                                      top: 12,
                                      bottom: 8,
                                    ),
                                    child: CircleAvatar(
                                      backgroundColor: colors.primaryContainer,
                                      child: Icon(
                                        Icons.holiday_village_outlined,
                                        color: colors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                  destinations: const [
                                    NavigationRailDestination(
                                      icon: Icon(Icons.home_outlined),
                                      selectedIcon: Icon(Icons.home),
                                      label: Text('Home'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.contacts_outlined),
                                      selectedIcon: Icon(Icons.contacts),
                                      label: Text('Directory'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.call_outlined),
                                      selectedIcon: Icon(Icons.call),
                                      label: Text('Contacts'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.settings_outlined),
                                      selectedIcon: Icon(Icons.settings),
                                      label: Text('Community'),
                                    ),
                                  ],
                                ),
                                const VerticalDivider(width: 1),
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

                    return Scaffold(
                      body: IndexedStack(
                        index: _selectedIndex,
                        children: pages,
                      ),
                      bottomNavigationBar: NavigationBar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) =>
                            setState(() => _selectedIndex = index),
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.contacts_outlined),
                            selectedIcon: Icon(Icons.contacts),
                            label: 'Directory',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.call_outlined),
                            selectedIcon: Icon(Icons.call),
                            label: 'Contacts',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.settings_outlined),
                            selectedIcon: Icon(Icons.settings),
                            label: 'Community',
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _StartupLoadingView extends StatelessWidget {
  const _StartupLoadingView();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.holiday_village_outlined,
              size: 48,
              color: colors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              AppConstants.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              AppConstants.location,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
