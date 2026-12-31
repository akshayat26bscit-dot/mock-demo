import '../models/community_contact.dart';

class ServiceCategorySpec {
  const ServiceCategorySpec({
    required this.key,
    required this.name,
    required this.providerCount,
    required this.roleTitle,
    required this.availability,
    required this.isEmergency,
  });

  final String key;
  final String name;
  final int providerCount;
  final String roleTitle;
  final String availability;
  final bool isEmergency;
}

/// Official 7 service categories totaling exactly 36 provider slots:
/// - Plumbing: 2 (assumed label for the unnamed "-2" entry)
/// - Electrical: 5
/// - Water Supply: 4
/// - Cleaning: 10
/// - Security: 6
/// - Carpentry: 4
/// - General Maintenance: 5
/// Total: 2 + 5 + 4 + 10 + 6 + 4 + 5 = 36 providers.
abstract final class ServiceCatalog {
  static const int totalCategories = 7;
  static const int totalProviders = 36;

  static const List<ServiceCategorySpec> categories = <ServiceCategorySpec>[
    ServiceCategorySpec(
      key: 'plumbing',
      name: 'Plumbing',
      providerCount: 2,
      roleTitle: 'Plumbing & pipeline service',
      availability: 'Daily, 8 AM - 7 PM',
      isEmergency: false,
    ),
    ServiceCategorySpec(
      key: 'electrical',
      name: 'Electrical',
      providerCount: 5,
      roleTitle: 'Electrical & wiring service',
      availability: 'Daily, 8 AM - 8 PM',
      isEmergency: false,
    ),
    ServiceCategorySpec(
      key: 'water_supply',
      name: 'Water Supply',
      providerCount: 4,
      roleTitle: 'Water supply & tank operations',
      availability: 'Daily, 6 AM - 8 PM',
      isEmergency: false,
    ),
    ServiceCategorySpec(
      key: 'cleaning',
      name: 'Cleaning',
      providerCount: 10,
      roleTitle: 'Housekeeping & sanitation service',
      availability: 'Daily, 7 AM - 5 PM',
      isEmergency: false,
    ),
    ServiceCategorySpec(
      key: 'security',
      name: 'Security',
      providerCount: 6,
      roleTitle: 'Gate & premises security guard',
      availability: '24 x 7 Shift Rotation',
      isEmergency: true,
    ),
    ServiceCategorySpec(
      key: 'carpentry',
      name: 'Carpentry',
      providerCount: 4,
      roleTitle: 'Carpentry & door/window repair',
      availability: 'Mon - Sat, 9 AM - 6 PM',
      isEmergency: false,
    ),
    ServiceCategorySpec(
      key: 'general_maintenance',
      name: 'General Maintenance',
      providerCount: 5,
      roleTitle: 'General civil & upkeep maintenance',
      availability: 'Mon - Sat, 8 AM - 6 PM',
      isEmergency: false,
    ),
  ];

  static List<String> get categoryNames =>
      categories.map((c) => c.name).toList(growable: false);

  static List<CommunityContact> buildInitialProviders() {
    final providers = <CommunityContact>[];
    for (final spec in categories) {
      for (var i = 1; i <= spec.providerCount; i++) {
        final padded = i.toString().padLeft(2, '0');
        providers.add(
          CommunityContact(
            id: 'svc-${spec.key}-$padded',
            name: '${spec.name} Provider $i',
            category: spec.name,
            roleOrService: spec.roleTitle,
            phone: '',
            availability: spec.availability,
            locationNote: 'Serves Buildings 1-3 & Rental Building',
            isEmergency: spec.isEmergency,
          ),
        );
      }
    }
    return providers;
  }
}
