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

/// Official 7 service categories totaling exactly 36 fictional provider profiles
/// with inactive placeholder phone numbers (00000 00001..00000 00036) until an
/// administrator updates and verifies actual contact numbers.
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

  static const Map<String, List<(String, String, String, String)>>
      _fictionalProfiles = <String, List<(String, String, String, String)>>{
    'plumbing': <(String, String, String, String)>[
      (
        'Karthik Subramanian',
        'Pipeline & Leak Repair Specialist',
        'Mon - Sat, 8:00 AM - 7:00 PM',
        'Fictional profile for bathroom fittings, concealed leak checks, and tap replacements across all apartments and rental houses.',
      ),
      (
        'Muruganandam P',
        'Drainage & Overhead Line Plumber',
        'Tue - Sun, 8:30 AM - 6:30 PM',
        'Fictional profile handling drainage unclogging, motor inlet lines, and kitchen sink plumbing.',
      ),
    ],
    'electrical': <(String, String, String, String)>[
      (
        'Senthil Nathan',
        'Switchboard & MCB Electrician',
        'Daily, 8:00 AM - 8:00 PM',
        'Fictional profile covering tripping breakers, ceiling fan fitting, and indoor wiring faults.',
      ),
      (
        'Prakash Rajendran',
        'Inverter & Power Backup Technician',
        'Mon - Sat, 9:00 AM - 7:00 PM',
        'Fictional profile assisting with UPS connections, battery checks, and backup line maintenance.',
      ),
      (
        'Vignesh Kumar',
        'Common Area Lighting Technician',
        'Daily, 10:00 AM - 8:00 PM',
        'Fictional profile maintaining corridor LEDs, parking lamps, and outdoor timer switches.',
      ),
      (
        'Arun Pandian',
        'Appliance & Socket Electrician',
        'Mon - Sat, 8:30 AM - 6:30 PM',
        'Fictional profile supporting geyser wiring, AC socket installation, and earthing inspection.',
      ),
      (
        'Balamurugan S',
        'Pump Panel & Main Line Electrician',
        'Daily, 7:30 AM - 7:30 PM',
        'Fictional profile covering borewell starter panels, voltage stabilizers, and distribution boards.',
      ),
    ],
    'water_supply': <(String, String, String, String)>[
      (
        'Suresh Velusamy',
        'Morning Tank & Valve Operator',
        'Daily, 5:30 AM - 1:30 PM',
        'Fictional profile overseeing morning sump pumping, overhead tank filling, and building line valves.',
      ),
      (
        'Ramesh Loganathan',
        'Evening Water Distribution Operator',
        'Daily, 1:30 PM - 9:00 PM',
        'Fictional profile coordinating evening water release schedules for Buildings 1-3 and Rental Building.',
      ),
      (
        'Manikandan T',
        'Borewell & Motor Caretaker',
        'Mon - Sat, 6:00 AM - 6:00 PM',
        'Fictional profile monitoring borewell depth, suction motors, and routine filter cleaning.',
      ),
      (
        'Dhanasekar M',
        'Tanker Coordination & Quality Check',
        'Daily, 7:00 AM - 7:00 PM',
        'Fictional profile tracking supplemental tanker delivery logs and overhead tank sanitization dates.',
      ),
    ],
    'cleaning': <(String, String, String, String)>[
      (
        'Lakshmi Narayanan',
        'Building 1 Corridor Housekeeping',
        'Daily, 7:00 AM - 1:00 PM',
        'Fictional profile for sweeping, mopping, and staircase upkeep inside Building 1 (Hill View).',
      ),
      (
        'Selvi Murugan',
        'Building 1 Common Area Staff',
        'Daily, 8:00 AM - 4:00 PM',
        'Fictional profile handling lobby glass, railing wipe-downs, and waste bin clearance for Building 1.',
      ),
      (
        'Anitha Krishnan',
        'Building 2 Corridor Housekeeping',
        'Daily, 7:00 AM - 1:00 PM',
        'Fictional profile responsible for floor sweeping and stairwell cleaning in Building 2 (Coconut Grove).',
      ),
      (
        'Kavitha Ganesan',
        'Building 2 Common Area Staff',
        'Daily, 8:00 AM - 4:00 PM',
        'Fictional profile supporting lift/lobby cleaning and dry-waste collection in Building 2.',
      ),
      (
        'Revathi Shanmugam',
        'Building 3 Corridor Housekeeping',
        'Daily, 7:00 AM - 1:00 PM',
        'Fictional profile responsible for daily corridor maintenance inside Building 3 (Temple View).',
      ),
      (
        'Mala Periyasamy',
        'Building 3 Common Area Staff',
        'Daily, 8:00 AM - 4:00 PM',
        'Fictional profile handling landing cleaning and waste segregation checks in Building 3.',
      ),
      (
        'Geetha Raman',
        'Rental Building Housekeeping',
        'Daily, 7:30 AM - 1:30 PM',
        'Fictional profile covering shared passages and exterior entrance cleaning for Rental Houses R-1 to R-6.',
      ),
      (
        'Vasanthi Palanisamy',
        'Courtyard & Parking Sweeper',
        'Daily, 6:30 AM - 12:30 PM',
        'Fictional profile maintaining open parking bays, main driveway, and leaf clearance.',
      ),
      (
        'Saroja Thangavel',
        'Segregated Waste Collector',
        'Daily, 7:00 AM - 11:30 AM',
        'Fictional profile assisting with wet/dry door-to-door waste collection across all buildings.',
      ),
      (
        'Padma Veerappan',
        'Sanitation & Deep-Clean Support',
        'Mon - Sat, 9:00 AM - 5:00 PM',
        'Fictional profile scheduled for weekly terrace sweeping, wash area scrubbing, and disinfection.',
      ),
    ],
    'security': <(String, String, String, String)>[
      (
        'Rajeshwari K',
        'Main Gate Day Shift Guard',
        'Daily, 6:00 AM - 2:00 PM',
        'Fictional profile managing morning visitor entry register and delivery verification at the main gate.',
      ),
      (
        'Muthusamy R',
        'Main Gate Evening Shift Guard',
        'Daily, 2:00 PM - 10:00 PM',
        'Fictional profile overseeing evening gate logs, vehicle parking checks, and guest announcements.',
      ),
      (
        'Sivakumar N',
        'Night Patrol Guard (Shift A)',
        'Daily, 10:00 PM - 6:00 AM',
        'Fictional profile covering perimeter rounds across Buildings 1-3 and Rental Building during night hours.',
      ),
      (
        'Govindaraj P',
        'Night Patrol Guard (Shift B)',
        'Daily, 10:00 PM - 6:00 AM',
        'Fictional profile supporting gate vigilance, lock checks, and overnight emergency escalation.',
      ),
      (
        'Thangaraj V',
        'Building & Parking Attendant',
        'Mon - Sat, 7:00 AM - 7:00 PM',
        'Fictional profile assisting with resident parking discipline and service vendor badge sign-in.',
      ),
      (
        'Krishnamoorthy S',
        'Relief & Weekend Security Supervisor',
        'Sat - Sun & Relief Shifts (24 x 7)',
        'Fictional profile coordinating shift handovers, relief coverage, and visitor register audits.',
      ),
    ],
    'carpentry': <(String, String, String, String)>[
      (
        'Natraj Sundaram',
        'Door, Lock & Hinge Carpenter',
        'Mon - Sat, 9:00 AM - 6:00 PM',
        'Fictional profile handling main door alignment, latch/lock repairs, and sliding bolt replacements.',
      ),
      (
        'Elango Balasubramanian',
        'Modular Kitchen & Cabinet Repair',
        'Mon - Sat, 9:30 AM - 6:30 PM',
        'Fictional profile assisting with cabinet hinges, drawer channels, and wardrobe shutter adjustments.',
      ),
      (
        'Sathish Kumar',
        'Window Frame & Mesh Technician',
        'Tue - Sun, 9:00 AM - 6:00 PM',
        'Fictional profile covering wooden window latches, mosquito mesh frames, and minor beading fixes.',
      ),
      (
        'Saravanan D',
        'Furniture Assembly & Repair',
        'Mon - Sat, 10:00 AM - 7:00 PM',
        'Fictional profile supporting bed/table assembly, shelf mounting, and wooden partition touch-ups.',
      ),
    ],
    'general_maintenance': <(String, String, String, String)>[
      (
        'Venkatesh Iyer',
        'Civil Touch-Up & Masonry Helper',
        'Mon - Sat, 8:00 AM - 5:30 PM',
        'Fictional profile covering plaster patch repairs, tile grouting, and compound wall minor fixes.',
      ),
      (
        'Arumugam K',
        'Painting & Damp-Seal Maintenance',
        'Mon - Sat, 8:30 AM - 6:00 PM',
        'Fictional profile assisting with corridor touch-up painting, grill priming, and hairline crack sealing.',
      ),
      (
        'Jeganathan M',
        'Garden & Common Grounds Care',
        'Daily, 6:30 AM - 12:30 PM',
        'Fictional profile maintaining pathway plants, trimming shrubs, and rainwater trench cleaning.',
      ),
      (
        'Chandran P',
        'Roof & Rainwater Pit Maintenance',
        'Mon - Sat, 8:00 AM - 5:00 PM',
        'Fictional profile checking terrace outlets, monsoon drain grates, and recharge pit covers.',
      ),
      (
        'Palanivel R',
        'Handyman & General Upkeep Coordinator',
        'Mon - Sat, 8:00 AM - 6:00 PM',
        'Fictional profile handling signage mounting, minor iron gate oil/weld checks, and miscellaneous upkeep.',
      ),
    ],
  };

  static List<String> get categoryNames =>
      categories.map((c) => c.name).toList(growable: false);

  static String inactivePlaceholderPhone(int serialNumber) {
    final suffix = serialNumber.toString().padLeft(5, '0');
    return '00000 $suffix';
  }

  static List<CommunityContact> buildInitialProviders() {
    final providers = <CommunityContact>[];
    var serial = 1;

    for (final spec in categories) {
      final profileList = _fictionalProfiles[spec.key] ?? const [];
      for (var i = 0; i < spec.providerCount; i++) {
        final padded = (i + 1).toString().padLeft(2, '0');
        final hasEntry = i < profileList.length;
        final name =
            hasEntry ? profileList[i].$1 : '${spec.name} Provider ${i + 1}';
        final role = hasEntry ? profileList[i].$2 : spec.roleTitle;
        final availability = hasEntry ? profileList[i].$3 : spec.availability;
        final bio = hasEntry
            ? profileList[i].$4
            : 'Fictional profile awaiting verified details from the administrator.';

        providers.add(
          CommunityContact(
            id: 'svc-${spec.key}-$padded',
            name: name,
            category: spec.name,
            roleOrService: role,
            phone: inactivePlaceholderPhone(serial),
            availability: availability,
            locationNote: 'Inactive placeholder number · Pending verification',
            profileBio: bio,
            serviceArea: 'Buildings 1-3 & Rental Building',
            isEmergency: spec.isEmergency,
            isFictional: true,
            isVerified: false,
          ),
        );
        serial++;
      }
    }
    return providers;
  }
}
