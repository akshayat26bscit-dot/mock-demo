import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/seed_data.dart';
import 'package:rainwater_calculator/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  CommunityController seededController() {
    return CommunityController(
      initialResidents: SeedData.initialResidents(),
      initialContacts: SeedData.initialContacts(),
    );
  }

  test('uses blue-and-white theme palette', () {
    expect(AppTheme.light.colorScheme.primary, AppTheme.seed);
    expect(AppTheme.light.scaffoldBackgroundColor, AppTheme.iceSurface);
    expect(AppTheme.light.colorScheme.surface, Colors.white);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  testWidgets('renders mobile bottom navigation bar and Home dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.location), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Directory'), findsWidgets);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
  });

  testWidgets('renders tablet navigation rail on medium screens', (tester) async {
    tester.view.physicalSize = const Size(900, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
  });

  testWidgets('renders desktop extended sidebar and responsive grids', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text(AppConstants.appShortName), findsOneWidget);
    expect(find.text('Offline Ready'), findsWidgets);

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Community Directory'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Essential Contacts'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('navigates to Directory, searches, and opens resident profile', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Community Directory'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Kavitha');
    await tester.pumpAndSettle();

    expect(find.text('Kavitha Natarajan'), findsOneWidget);

    await tester.tap(find.text('Kavitha Natarajan'));
    await tester.pumpAndSettle();

    expect(find.text('Resident Profile'), findsOneWidget);
    expect(find.text('Copy Phone'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('School Principal'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('School Principal'), findsOneWidget);
  });

  testWidgets('opens Add Resident form and validates required inputs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Resident'));
    await tester.pumpAndSettle();

    expect(find.text('Add Resident'), findsOneWidget);
    expect(find.text('Coimbatore-Senjerimalai'), findsOneWidget);
    expect(find.text('Fixed'), findsOneWidget);
    expect(find.text('Select Village'), findsNothing);
    expect(find.text('Select Location'), findsNothing);
    expect(find.text('Select Community'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter full name.'), findsOneWidget);
    expect(find.text('Please enter phone number.'), findsOneWidget);
  });

  testWidgets('navigates to Contacts and Community settings tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(ConnectaCommunityApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Essential Contacts'), findsOneWidget);
    expect(find.text('Main Gate Security Desk'), findsOneWidget);

    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('Community & Settings'), findsOneWidget);
    expect(find.text('Coimbatore-Senjerimalai'), findsOneWidget);
    expect(find.text('Fixed'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dark'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dark'), findsOneWidget);
  });
}
