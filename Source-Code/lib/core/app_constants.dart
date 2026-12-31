import 'package:material_ui/material_ui.dart';

abstract final class AppConstants {
  static const String appName = 'Connecta-Community';
  static const String appShortName = 'Connecta';
  static const String communityName = 'Senjerimalai Residential Community';
  static const String location = 'Coimbatore-Senjerimalai';
  static const String fixedDistrict = 'Coimbatore';
  static const String fixedVillage = 'Senjerimalai';
  static const String fixedState = 'Tamil Nadu';
  static const String fixedPincode = '641671';
  static const bool isLocationLocked = true;
  static const String locationDetail =
      'Senjerimalai, Sulur Taluk, Coimbatore, Tamil Nadu - 641671';
  static const String officeHours = 'Mon - Sat, 9:00 AM - 6:00 PM';
  static const String officeEmail = 'office@connecta-senjerimalai.example';
  static const String officePhone = '0422 200 0100';
  static const String appVersion = '1.0.0';

  static const String storageResidentsKey = 'connecta_residents_v1';
  static const String storageContactsKey = 'connecta_contacts_v1';
  static const String storageThemeModeKey = 'connecta_theme_mode_v1';
  static const String storageSeededKey = 'connecta_seeded_v1';
  static const String storageFlatOwnershipKey = 'connecta_flat_ownership_v1';
  static const String storageOwnershipSeededKey = 'connecta_ownership_seeded_v1';
  static const String storageRentalHousesKey = 'connecta_rental_houses_v1';
  static const String storageRentalsSeededKey = 'connecta_rentals_seeded_v1';
  static const String storageServices36SeededKey = 'connecta_services_36_seeded_v1';
  static const String storageServiceProfilesSeededKey =
      'connecta_service_profiles_v1';
  static const String storageProviderReviewsKey = 'connecta_provider_reviews_v1';
  static const String storageReviewsSeededKey = 'connecta_reviews_seeded_v1';
  static const String storageIssuesKey = 'connecta_issues_v1';
  static const String storageNotificationsKey = 'connecta_notifications_v1';
  static const String storageAnnouncementsKey = 'connecta_announcements_v1';
  static const String storageTutorialCompletedKey = 'connecta_tutorial_done_v1';
  static const String storageUsersKey = 'connecta_users_v1';
  static const String storageAuthSeededKey = 'connecta_auth_seeded_v1';
  static const String storageSessionUserIdKey = 'connecta_session_uid_v1';
  static const String storageFailedAttemptsKey = 'connecta_failed_attempts_v1';
  static const String storageLockoutUntilKey = 'connecta_lockout_until_v1';

  static const int minPasswordLength = 8;
  static const int maxFailedLoginAttempts = 5;
  static const int lockoutMinutes = 1;

  static const List<String> blocks = [
    'Building A - Hill View',
    'Building B - Coconut Grove',
    'Building C - Temple View',
  ];

  static const List<String> residencyTypes = [
    'Owner',
    'Tenant',
    'Family Member',
    'Caretaker',
  ];

  static const List<String> memberRoles = [
    'Resident',
    'President',
    'Secretary',
    'Treasurer',
    'Block Rep',
    'Volunteer',
    'Security',
  ];

  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  static const List<String> contactCategories = [
    'Plumbing',
    'Electrical',
    'Water Supply',
    'Cleaning',
    'Security',
    'Carpentry',
    'General Maintenance',
  ];

  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1080;
  static const double maxContentWidth = 1240;
}
