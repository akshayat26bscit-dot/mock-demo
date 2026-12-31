import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/core/app_constants.dart';
import 'package:rainwater_calculator/models/community_issue.dart';
import 'package:rainwater_calculator/models/user_account.dart';
import 'package:rainwater_calculator/providers/auth_controller.dart';
import 'package:rainwater_calculator/providers/community_controller.dart';
import 'package:rainwater_calculator/services/auth_storage.dart';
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

  AuthController signedInAuth(UserRole role) {
    final users = AuthStorage.seedDefaultAccounts();
    final current = users.firstWhere((u) => u.role == role);
    return AuthController(
      initialUsers: users,
      initialSessionUser: current,
    );
  }

  test('uses blue-and-white theme palette', () {
    expect(AppTheme.light.colorScheme.primary, AppTheme.seed);
    expect(AppTheme.light.scaffoldBackgroundColor, AppTheme.iceSurface);
    expect(AppTheme.light.colorScheme.surface, Colors.white);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  testWidgets('shows AuthGate when signed out with fixed location', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthController(initialUsers: AuthStorage.seedDefaultAccounts());
    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: auth,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text(AppConstants.location), findsOneWidget);
    expect(find.text('Fixed'), findsOneWidget);
    expect(find.text('Select Village'), findsNothing);
    expect(find.text('Select Location'), findsNothing);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Create Resident Account'), findsOneWidget);
    expect(find.text(AppConstants.location), findsOneWidget);
    expect(find.text('Select Community'), findsNothing);
  });

  testWidgets('renders mobile bottom navigation bar and Home dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.location), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Flats'), findsOneWidget);
    expect(find.text('Directory'), findsWidgets);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);
  });

  testWidgets('displays 3 buildings and all 30 flats on Apartments screen', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.coordinator),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();

    expect(find.text('Apartments (30 Flats)'), findsOneWidget);
    expect(find.text('Building A - Hill View'), findsOneWidget);
    expect(find.text('A-101'), findsOneWidget);
    expect(find.text('A-110'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Building C - Temple View'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Building C - Temple View'), findsOneWidget);
    expect(find.text('C-101'), findsOneWidget);
    expect(find.text('C-110'), findsOneWidget);
  });

  testWidgets('shows Building 1 7 Sold / 3 Unsold and Admin Manage Owners screen', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Coordinator cannot see Manage Owners button.
    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.coordinator),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();
    expect(find.text('7 Sold'), findsOneWidget);
    expect(find.text('3 Unsold'), findsOneWidget);
    expect(find.text('Manage Owners'), findsNothing);

    // Admin can open Manage Owners and view Building 1 owner entries.
    await tester.pumpWidget(
      ConnectaCommunityApp(
        key: const ValueKey<String>('admin-b1-app'),
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Owners'), findsWidgets);
    await tester.tap(find.text('Manage Owners').first);
    await tester.pumpAndSettle();
    expect(find.text('Building 1 Owners'), findsOneWidget);
    expect(find.text('7 Sold'), findsOneWidget);
    expect(find.text('3 Unsold'), findsOneWidget);
    expect(find.text('A-101'), findsOneWidget);
  });

  testWidgets('shows Building 2 8 Sold / 2 Unsold and opens Building 2 Owners', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();
    expect(find.text('19 Sold'), findsOneWidget);
    expect(find.text('11 Unsold'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Building B - Coconut Grove'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('8 Sold'), findsOneWidget);
    expect(find.text('2 Unsold'), findsOneWidget);
    await tester.tap(find.text('Manage Owners').last);
    await tester.pumpAndSettle();
    expect(find.text('Building 2 Owners'), findsOneWidget);
    expect(find.text('8 Sold'), findsOneWidget);
    expect(find.text('2 Unsold'), findsOneWidget);
    expect(find.text('B-101'), findsOneWidget);
  });

  testWidgets('shows Building 3 4 Sold / 6 Unsold and opens Building 3 Owners', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();
    expect(find.text('19 Sold'), findsOneWidget);
    expect(find.text('11 Unsold'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Building C - Temple View'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('4 Sold'), findsOneWidget);
    expect(find.text('6 Unsold'), findsOneWidget);
    await tester.tap(find.text('Manage Owners').last);
    await tester.pumpAndSettle();
    expect(find.text('Building 3 Owners'), findsOneWidget);
    expect(find.text('4 Sold'), findsOneWidget);
    expect(find.text('6 Unsold'), findsOneWidget);
    expect(find.text('C-101'), findsOneWidget);
  });

  testWidgets('displays separate Rental Building with 6 houses (3 occupied, 3 vacant)', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flats'));
    await tester.pumpAndSettle();

    expect(find.text('Open Rental Building'), findsOneWidget);
    await tester.tap(find.text('Open Rental Building'));
    await tester.pumpAndSettle();

    expect(find.text('Rental Building (6 Houses)'), findsOneWidget);
    expect(find.text('6 Houses'), findsOneWidget);
    expect(find.text('3 Occupied'), findsOneWidget);
    expect(find.text('3 Vacant'), findsOneWidget);
    expect(find.text('R-1'), findsOneWidget);
    expect(find.text('R-6'), findsOneWidget);
    expect(find.text('Enter Family'), findsNWidgets(3));
  });

  testWidgets('renders tablet navigation rail on medium screens', (tester) async {
    tester.view.physicalSize = const Size(900, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.coordinator),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
  });

  testWidgets('renders desktop extended sidebar and responsive grids', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text(AppConstants.appShortName), findsOneWidget);
    expect(find.text('Offline Ready'), findsWidgets);

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Community Directory'), findsOneWidget);
    expect(find.text('Official (22)'), findsOneWidget);
    await tester.tap(find.text('Member Records'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Call Portal (36)'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('enforces RBAC between Resident and Administrator roles', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    // Residents cannot add new residents or see admin user management.
    expect(find.text('Add Resident'), findsNothing);
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('Manage Users & Roles'), findsNothing);

    // Administrators can access Manage Users & Roles.
    await tester.pumpWidget(
      ConnectaCommunityApp(
        key: const ValueKey<String>('admin-app'),
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Manage Users & Roles'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Manage Users & Roles'), findsOneWidget);
  });

  testWidgets('navigates to Directory, searches, and opens resident profile', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Community Directory'), findsOneWidget);
    expect(find.text('Official (22)'), findsOneWidget);
    expect(find.text('Owners (19)'), findsOneWidget);
    expect(find.text('Rented (3)'), findsOneWidget);
    await tester.tap(find.text('Member Records'));
    await tester.pumpAndSettle();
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

  testWidgets('shows official 19 owners + 3 rented families directory with resident privacy', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();

    expect(find.text('Official (22)'), findsOneWidget);
    expect(find.text('Owners (19)'), findsOneWidget);
    expect(find.text('Rented (3)'), findsOneWidget);
    expect(find.text('Pending owner details'), findsWidgets);
    expect(find.text('Building 1 · Flat A-101'), findsOneWidget);
    expect(
      find.text('Resident view: phone & private details hidden'),
      findsWidgets,
    );
    expect(find.text('Enter Details'), findsNothing);

    await tester.tap(find.text('Rented (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Rental Building · House R-1'), findsOneWidget);
    expect(find.text('Rental Building · House R-3'), findsOneWidget);
    expect(find.text('Pending family details'), findsWidgets);
  });

  testWidgets('removes Add Resident from Home and Directory and restricts CRUD to Admin Management', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();

    // Even Admins do not see Add Resident on Home or in the Directory portal.
    expect(find.text('Add Resident'), findsNothing);
    expect(find.text('Admin Panel'), findsOneWidget);

    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();
    expect(find.text('Add Resident'), findsNothing);
    await tester.tap(find.text('Member Records'));
    await tester.pumpAndSettle();
    expect(find.text('Add Resident'), findsNothing);

    // Go back Home and open Admin Management to manage all 4 record types.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin Panel'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Management'), findsOneWidget);
    expect(find.text('Apartment Records'), findsOneWidget);
    expect(find.text('Rental Building Records'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Resident Records'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Resident Records'), findsOneWidget);
    expect(find.text('Add Resident'), findsOneWidget);

    await tester.tap(find.text('Add Resident'));
    await tester.pumpAndSettle();
    expect(find.text('Coimbatore-Senjerimalai'), findsOneWidget);
    expect(find.text('Fixed'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter full name.'), findsOneWidget);
    expect(find.text('Please enter phone number.'), findsOneWidget);
  });

  testWidgets('displays 7 service categories totaling 36 providers', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();

    // Call Portal shows 7 separate category cards with live provider counts.
    expect(find.text('Call Portal (36)'), findsOneWidget);
    expect(find.text('Senjerimalai Call Portal'), findsOneWidget);
    expect(find.text('Plumbing'), findsOneWidget);
    expect(find.text('2 Providers'), findsOneWidget);
    expect(find.text('Electrical'), findsOneWidget);
    expect(find.text('5 Providers'), findsNWidgets(2));
    expect(find.text('Water Supply'), findsOneWidget);
    expect(find.text('4 Providers'), findsNWidgets(2));
    expect(find.text('Cleaning'), findsOneWidget);
    expect(find.text('10 Providers'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);
    expect(find.text('6 Providers'), findsOneWidget);
    expect(find.text('Carpentry'), findsOneWidget);
    expect(find.text('General Maintenance'), findsOneWidget);
    expect(find.text('Add Provider'), findsNothing);

    // Tapping Plumbing card opens dedicated CategoryProvidersScreen.
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();
    expect(find.text('Plumbing (2)'), findsOneWidget);
    expect(find.text('Fictional Profile'), findsWidgets);
    expect(find.text('Karthik Subramanian'), findsOneWidget);
    expect(find.text('Muruganandam P'), findsOneWidget);
    expect(find.text('Mon - Sat, 8:00 AM - 7:00 PM'), findsOneWidget);
    expect(find.text('Tue - Sun, 8:30 AM - 6:30 PM'), findsOneWidget);
    expect(find.text('00000 00001'), findsOneWidget);
    expect(find.text('00000 00002'), findsOneWidget);
    expect(find.text('Call Now'), findsNWidgets(2));
    expect(
      find.text('Call Now stays disabled for inactive placeholder numbers (00000 000xx) until an administrator updates and verifies each contact number.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Karthik Subramanian'));
    await tester.pumpAndSettle();
    expect(find.text('Provider Profile'), findsOneWidget);
    expect(find.text('Fictional Profile'), findsOneWidget);
    expect(find.text('00000 00001'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('Copy'), findsNothing);
    expect(find.text('Call Now (Pending Verification)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ratings & Reviews'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Ratings & Reviews'), findsOneWidget);
    expect(find.text('Sample Data'), findsOneWidget);
    expect(find.text('Rate & Review'), findsOneWidget);

    await tester.tap(find.text('Rate & Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();
    expect(find.text('1 resident review(s)'), findsOneWidget);
    expect(find.text('Edit My Review'), findsOneWidget);
  });

  testWidgets('Verified provider enables active Call Now sheet', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    final firstPlumber =
        controller.contacts.firstWhere((c) => c.category == 'Plumbing');
    await controller.updateContact(
      firstPlumber.copyWith(
        phone: '98765 43210',
        isFictional: false,
        isVerified: true,
        locationNote: 'Verified local plumber',
      ),
    );

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: controller,
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();

    expect(find.text('Verified Contact Number'), findsOneWidget);
    expect(find.text('98765 43210'), findsOneWidget);
    expect(find.text('1 Verified'), findsOneWidget);

    await tester.tap(find.text('Call Now').first);
    await tester.pumpAndSettle();
    expect(find.text('Primary Verified Contact'), findsOneWidget);
    expect(find.text('tel:9876543210'), findsOneWidget);
    expect(find.text('Copy Number to Dial'), findsOneWidget);
  });

  testWidgets('hides resident, rental, and unverified provider personal phones from residents', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    final sampleResident = controller.residents.first;
    final r1 = controller.rentalHouseByCode('R-1')!;
    await controller.saveRentalHouse(
      r1.copyWith(
        tenantName: 'Entered Family R1',
        phone: '90000 55999',
        familyCount: 3,
      ),
    );
    final firstPlumber =
        controller.contacts.firstWhere((c) => c.category == 'Plumbing');
    await controller.updateContact(
      firstPlumber.copyWith(
        phone: '98765 11111',
        isFictional: false,
        isVerified: false,
      ),
    );

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: controller,
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    // Home dashboard never shows personal phones or copy buttons to residents.
    expect(find.text(sampleResident.phone), findsNothing);
    expect(find.text('Phone private'), findsWidgets);
    expect(find.text('Copy'), findsNothing);

    // Rental Building hides tenant personal phones from residents.
    await tester.tap(find.text('Rental Building (6 Houses)'));
    await tester.pumpAndSettle();
    expect(find.text('90000 55999'), findsNothing);
    expect(find.text('Personal phone private'), findsWidgets);

    // Navigate back Home, open Directory Member Records and ResidentDetailScreen.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Directory'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Member Records'));
    await tester.pumpAndSettle();
    expect(find.text(sampleResident.phone), findsNothing);
    expect(find.text('Copy'), findsNothing);
    await tester.tap(find.text(sampleResident.fullName).first);
    await tester.pumpAndSettle();
    expect(find.text(sampleResident.phone), findsNothing);
    expect(find.text('Copy Phone'), findsNothing);
    expect(find.text('Personal Contact Private'), findsOneWidget);

    // Unverified real provider phone stays hidden from residents with Call Now disabled.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contacts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plumbing'));
    await tester.pumpAndSettle();
    expect(find.text('98765 11111'), findsNothing);
    expect(find.text('Pending admin verification'), findsOneWidget);
  });

  testWidgets('Issue Portal supports 8 categories, priority, description, and optional photos', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Issue Portal'));
    await tester.pumpAndSettle();

    expect(find.text('Senjerimalai Issue Portal'), findsOneWidget);
    expect(find.text('Plumbing'), findsWidgets);
    expect(find.text('Electrical'), findsWidgets);
    expect(find.text('Water Supply'), findsWidgets);
    expect(find.text('Cleaning'), findsWidgets);
    expect(find.text('Security'), findsWidgets);
    expect(find.text('Road'), findsWidgets);
    expect(find.text('Building Maintenance'), findsWidgets);
    expect(find.text('Other'), findsWidgets);

    // Quick-report Road issue with Urgent priority and optional photo attachment.
    await tester.tap(find.text('Road').first);
    await tester.pumpAndSettle();
    expect(find.text('Report Community Issue'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Pothole near main entrance',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Deep pothole causing trouble for two-wheelers near the security gate.',
    );
    await tester.tap(find.text('Urgent'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Photo'));
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(dialogFields.at(0), 'pothole_gate.jpg');
    await tester.enterText(dialogFields.at(1), 'Near gate lamp post');
    await tester.tap(find.text('Attach'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Submit Issue'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Submit Issue'));
    await tester.pumpAndSettle();

    expect(find.text('Pothole near main entrance'), findsOneWidget);
    expect(find.text('Urgent Priority'), findsOneWidget);
    expect(find.text('Submitted'), findsOneWidget);
    expect(find.textContaining('pothole_gate.jpg'), findsOneWidget);
    expect(find.textContaining('CMP-'), findsOneWidget);
    expect(find.text('Review & Assign'), findsNothing);
    expect(find.byTooltip('Coordinator complaint alerts'), findsNothing);
    expect(find.byTooltip('My status updates'), findsOneWidget);
  });

  testWidgets('Coordinator receives complaint alert, reviews, and assigns suitable provider', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    final now = DateTime.now();
    await controller.reportIssue(
      CommunityIssue(
        id: 'iss-plumb-test',
        title: 'Main pipe valve leak',
        category: IssueCategory.plumbing,
        description: 'Constant dripping observed near Building A ground floor.',
        priority: IssuePriority.high,
        reporterUserId: 'usr-res',
        reporterName: 'Resident Member',
        reporterUnit: 'Building A · A-102',
        createdAt: now,
        updatedAt: now,
      ),
    );

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: controller,
        authController: signedInAuth(UserRole.coordinator),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Issue Portal'));
    await tester.pumpAndSettle();

    expect(find.text('CMP-${now.year}-0001'), findsOneWidget);
    expect(find.text('Review & Assign'), findsOneWidget);
    expect(find.byTooltip('Coordinator complaint alerts'), findsOneWidget);

    await tester.tap(find.byTooltip('Coordinator complaint alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Coordinator Alerts'), findsOneWidget);
    expect(find.text('New Complaint: CMP-${now.year}-0001'), findsOneWidget);

    await tester.tap(find.text('New Complaint: CMP-${now.year}-0001'));
    await tester.pumpAndSettle();
    expect(find.text('Review Complaint'), findsOneWidget);

    await tester.tap(find.text('Unassigned (no provider yet)'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Karthik Subramanian').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Review & Assign'));
    await tester.pumpAndSettle();

    expect(find.text('Assigned to Karthik Subramanian · Plumbing'), findsOneWidget);
    expect(find.text('Provider Assigned'), findsOneWidget);
    expect(controller.unreadComplaintNotificationsCount, 0);
    expect(controller.unreadResidentNotificationsCount('usr-res'), 1);
  });

  testWidgets('Resident tracks complaint by ID across 5 stages and receives status updates', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final residentAuth = signedInAuth(UserRole.resident);
    final residentUser = residentAuth.currentUser!;
    final controller = seededController();
    final now = DateTime.now();

    final saved = await controller.reportIssue(
      CommunityIssue(
        id: 'iss-track-test',
        title: 'Corridor light replacement',
        category: IssueCategory.electrical,
        description: 'Second floor LED light is not turning on.',
        priority: IssuePriority.medium,
        reporterUserId: residentUser.id,
        reporterName: residentUser.fullName,
        reporterUnit: residentUser.unitLabel,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await controller.updateIssueStatus(
      issueId: saved.id,
      status: IssueStatus.underReview,
      adminNote: 'Coordinator reviewing fixture stock.',
    );

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: controller,
        authController: residentAuth,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Issue Portal'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('My status updates'));
    await tester.pumpAndSettle();
    expect(find.text('My Status Updates'), findsOneWidget);
    expect(
      find.text('Status Update: ${saved.complaintId}'),
      findsOneWidget,
    );
    await tester.tap(find.text('Status Update: ${saved.complaintId}'));
    await tester.pumpAndSettle();

    expect(find.text('Track Complaint'), findsOneWidget);
    expect(find.text('Complaint Progress (5 Stages)'), findsOneWidget);
    expect(find.text('Submitted'), findsWidgets);
    expect(find.text('Under Review'), findsWidgets);
    expect(find.text('Provider Assigned'), findsWidgets);
    expect(find.text('In Progress'), findsWidgets);
    expect(find.text('Resolved'), findsWidgets);
    expect(find.text('Status History'), findsOneWidget);
    expect(controller.unreadResidentNotificationsCount(residentUser.id), 0);
  });

  testWidgets('Emergency Help displays India 112, Ambulance, Fire, and Police options', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('112 SOS'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Help'), findsOneWidget);
    expect(find.text('112'), findsOneWidget);
    expect(find.text('India National Emergency Helpline'), findsOneWidget);
    expect(find.text('Call 112 Now'), findsOneWidget);
    expect(find.text('Ambulance'), findsOneWidget);
    expect(find.text('108'), findsOneWidget);
    expect(find.text('Fire & Rescue'), findsOneWidget);
    expect(find.text('101'), findsOneWidget);
    expect(find.text('Police Assistance'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('Coimbatore-Senjerimalai'), findsWidgets);

    await tester.tap(find.text('Call 112 Now'));
    await tester.pumpAndSettle();
    expect(find.text('tel:112'), findsOneWidget);
    expect(find.text('Copy 112 to Dial'), findsOneWidget);
    expect(find.text('Copy Address for Responder'), findsOneWidget);
  });

  testWidgets('Admin can publish Community Announcements while residents are view-only', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = seededController();
    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: controller,
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Community Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Published by Administrators'), findsOneWidget);
    expect(find.text('Publish Update'), findsNothing);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        key: const ValueKey<String>('admin-ann-app'),
        controller: controller,
        authController: signedInAuth(UserRole.admin),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community Announcements'));
    await tester.pumpAndSettle();
    expect(find.text('Publish Announcement'), findsWidgets);

    await tester.tap(find.text('Publish Update'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricity Update').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'EB transformer maintenance',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Power shutdown expected from 10 AM to 1 PM.',
    );
    await tester.tap(find.text('Publish'));
    await tester.pumpAndSettle();
    expect(find.text('EB transformer maintenance'), findsOneWidget);
    expect(find.text('Electricity Update'), findsWidgets);
  });

  testWidgets('shows First-Time Welcome Tutorial automatically with Skip and Get Started', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // First-time launch with Skip button.
    final skipController = CommunityController(
      initialResidents: SeedData.initialResidents(),
      initialContacts: SeedData.initialContacts(),
      initialTutorialCompleted: false,
    );
    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: skipController,
        authController: AuthController(
          initialUsers: AuthStorage.seedDefaultAccounts(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Connecta-Community'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(skipController.tutorialCompleted, isTrue);
    expect(find.text('Welcome Back'), findsOneWidget);

    // Step through all 6 slides and finish with Get Started.
    final startController = CommunityController(
      initialResidents: SeedData.initialResidents(),
      initialContacts: SeedData.initialContacts(),
      initialTutorialCompleted: false,
    );
    await tester.pumpWidget(
      ConnectaCommunityApp(
        key: const ValueKey<String>('tutorial-full-app'),
        controller: startController,
        authController: AuthController(
          initialUsers: AuthStorage.seedDefaultAccounts(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var step = 1; step <= 5; step++) {
      expect(find.text('Step $step of 6'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Step 6 of 6'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(startController.tutorialCompleted, isTrue);
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('How It Works & Support explains all 6 workflows and includes FAQs and office desk', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ConnectaCommunityApp(
        controller: seededController(),
        authController: signedInAuth(UserRole.resident),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('How It Works'), findsOneWidget);
    await tester.tap(find.text('How It Works'));
    await tester.pumpAndSettle();

    expect(find.text('How It Works & Support'), findsOneWidget);
    expect(find.text('1. Registration & Login'), findsOneWidget);
    expect(find.text('2. Community Directory Usage'), findsOneWidget);
    expect(find.text('3. Service Provider Calling'), findsOneWidget);
    expect(find.text('4. Complaint Submission'), findsOneWidget);
    expect(find.text('5. Complaint Tracking'), findsOneWidget);
    expect(find.text('6. Community Announcements'), findsOneWidget);
    expect(find.text('Replay Welcome Tutorial'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Help & Support'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Help & Support'), findsOneWidget);
    expect(
      find.text('Why are resident and owner phone numbers hidden?'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Senjerimalai Community Office Desk'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Senjerimalai Community Office Desk'), findsOneWidget);
  });
}
