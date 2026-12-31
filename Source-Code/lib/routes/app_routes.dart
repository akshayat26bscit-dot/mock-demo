import 'package:material_ui/material_ui.dart';

import '../models/resident.dart';
import '../providers/auth_controller.dart';
import '../providers/community_controller.dart';
import '../screens/admin_management_screen.dart';
import '../screens/announcements_screen.dart';
import '../screens/building_ownership_screen.dart';
import '../screens/category_providers_screen.dart';
import '../screens/emergency_help_screen.dart';
import '../screens/how_it_works_screen.dart';
import '../screens/issue_portal_screen.dart';
import '../screens/provider_detail_screen.dart';
import '../screens/rental_building_screen.dart';
import '../screens/resident_detail_screen.dart';
import '../screens/resident_form_screen.dart';
import '../screens/track_complaint_screen.dart';
import '../screens/user_management_screen.dart';
import '../screens/welcome_tutorial_screen.dart';

abstract final class AppRoutes {
  static Future<void> openResidentDetail(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
    required String residentId,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ResidentDetailScreen(
          controller: controller,
          authController: authController,
          residentId: residentId,
        ),
      ),
    );
  }

  static Future<Resident?> openResidentForm(
    BuildContext context, {
    required CommunityController controller,
    AuthController? authController,
    Resident? existing,
    String? initialBlock,
    String? initialDoorNumber,
  }) {
    return Navigator.of(context).push<Resident>(
      MaterialPageRoute<Resident>(
        builder: (_) => ResidentFormScreen(
          controller: controller,
          authController: authController,
          existing: existing,
          initialBlock: initialBlock,
          initialDoorNumber: initialDoorNumber,
        ),
      ),
    );
  }

  static Future<void> openUserManagement(
    BuildContext context, {
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => UserManagementScreen(authController: authController),
      ),
    );
  }

  static Future<void> openBuildingOwnership(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
    required String buildingCode,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BuildingOwnershipScreen(
          controller: controller,
          authController: authController,
          buildingCode: buildingCode,
        ),
      ),
    );
  }

  static Future<void> openRentalBuilding(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RentalBuildingScreen(
          controller: controller,
          authController: authController,
        ),
      ),
    );
  }

  static Future<void> openAdminManagement(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminManagementScreen(
          controller: controller,
          authController: authController,
        ),
      ),
    );
  }

  static Future<void> openCategoryProviders(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
    required String category,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CategoryProvidersScreen(
          controller: controller,
          authController: authController,
          category: category,
        ),
      ),
    );
  }

  static Future<void> openHowItWorks(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => HowItWorksScreen(
          controller: controller,
          authController: authController,
        ),
      ),
    );
  }

  static Future<void> openWelcomeTutorial(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (routeContext) => WelcomeTutorialScreen(
          onFinish: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  static Future<void> openAnnouncements(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AnnouncementsScreen(
          controller: controller,
          authController: authController,
        ),
      ),
    );
  }

  static Future<void> openEmergencyHelp(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const EmergencyHelpScreen(),
      ),
    );
  }

  static Future<void> openIssuePortal(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => IssuePortalScreen(
          controller: controller,
          authController: authController,
        ),
      ),
    );
  }

  static Future<void> openTrackComplaint(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
    String? initialComplaintId,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TrackComplaintScreen(
          controller: controller,
          authController: authController,
          initialComplaintId: initialComplaintId,
        ),
      ),
    );
  }

  static Future<void> openProviderDetail(
    BuildContext context, {
    required CommunityController controller,
    required AuthController authController,
    required String contactId,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProviderDetailScreen(
          controller: controller,
          authController: authController,
          contactId: contactId,
        ),
      ),
    );
  }
}
