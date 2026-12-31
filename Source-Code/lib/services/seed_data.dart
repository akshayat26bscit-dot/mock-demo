import '../core/app_constants.dart';
import '../models/apartment_structure.dart';
import '../models/community_contact.dart';
import '../models/flat_ownership.dart';
import '../models/rental_house.dart';
import '../models/resident.dart';

/// Sample synthetic community data for Coimbatore-Senjerimalai.
/// Residents are mapped to real flats across Building A, Building B, and Building C
/// (10 flats each, 30 flats total). All phone numbers and emails are fictional.
abstract final class SeedData {
  static List<Resident> initialResidents() {
    final now = DateTime.now();
    return <Resident>[
      Resident(
        id: 'res-101',
        fullName: 'Aravind Subramanian',
        phone: '90000 10001',
        email: 'aravind.s@connecta-demo.example',
        block: AppConstants.blocks[0],
        doorNumber: 'A-101',
        residencyType: 'Owner',
        role: 'President',
        occupation: 'Textile Engineer',
        bloodGroup: 'O+',
        familyCount: 4,
        vehicleNumber: 'TN 37 AB 1001',
        emergencyContactName: 'Lakshmi Subramanian',
        emergencyContactPhone: '90000 10101',
        notes: 'Association office coordination and water tank scheduling.',
        isVerified: true,
        isActive: true,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      Resident(
        id: 'res-102',
        fullName: 'Kavitha Natarajan',
        phone: '90000 10002',
        email: 'kavitha.n@connecta-demo.example',
        block: AppConstants.blocks[0],
        doorNumber: 'A-104',
        residencyType: 'Owner',
        role: 'Secretary',
        occupation: 'School Principal',
        bloodGroup: 'A+',
        familyCount: 3,
        vehicleNumber: 'TN 37 CD 2044',
        emergencyContactName: 'Ramesh Natarajan',
        emergencyContactPhone: '90000 10102',
        notes: 'Maintains meeting minutes and resident welcome kit.',
        isVerified: true,
        isActive: true,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(hours: 9)),
      ),
      Resident(
        id: 'res-103',
        fullName: 'Dinesh Murugan',
        phone: '90000 10007',
        email: 'dinesh.m@connecta-demo.example',
        block: AppConstants.blocks[0],
        doorNumber: 'A-107',
        residencyType: 'Owner',
        role: 'Block Rep',
        occupation: 'Agricultural Entrepreneur',
        bloodGroup: 'B+',
        familyCount: 6,
        vehicleNumber: 'TN 39 NP 6208',
        emergencyContactName: 'Priya Murugan',
        emergencyContactPhone: '90000 10107',
        notes: 'Coordinates rainwater pit checks for Building A.',
        isVerified: true,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Resident(
        id: 'res-104',
        fullName: 'Deepika Saravanan',
        phone: '90000 10011',
        email: 'deepika.s@connecta-demo.example',
        block: AppConstants.blocks[0],
        doorNumber: 'A-109',
        residencyType: 'Tenant',
        role: 'Resident',
        occupation: 'Pharmacist',
        bloodGroup: 'A+',
        familyCount: 2,
        vehicleNumber: 'TN 38 UV 2719',
        emergencyContactName: 'Saravanan K',
        emergencyContactPhone: '90000 10111',
        notes: 'Prefers message before calling during shift.',
        isVerified: false,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Resident(
        id: 'res-105',
        fullName: 'Senthil Kumar',
        phone: '90000 10003',
        email: 'senthil.k@connecta-demo.example',
        block: AppConstants.blocks[1],
        doorNumber: 'B-102',
        residencyType: 'Owner',
        role: 'Treasurer',
        occupation: 'Chartered Accountant',
        bloodGroup: 'B+',
        familyCount: 5,
        vehicleNumber: 'TN 37 EF 3312',
        emergencyContactName: 'Divya Senthil',
        emergencyContactPhone: '90000 10103',
        notes: 'Available after 6:30 PM for directory verification.',
        isVerified: true,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 2, hours: 6)),
      ),
      Resident(
        id: 'res-106',
        fullName: 'Nandhini Rajendran',
        phone: '90000 10008',
        email: 'nandhini.r@connecta-demo.example',
        block: AppConstants.blocks[1],
        doorNumber: 'B-105',
        residencyType: 'Family Member',
        role: 'Resident',
        occupation: 'Botany Lecturer',
        bloodGroup: 'O+',
        familyCount: 3,
        vehicleNumber: 'TN 37 QR 1932',
        emergencyContactName: 'Rajendran P',
        emergencyContactPhone: '90000 10108',
        notes: 'Leads terrace garden tips meetup.',
        isVerified: false,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      Resident(
        id: 'res-107',
        fullName: 'Meenakshi Sundaram',
        phone: '90000 10004',
        altPhone: '0422 200 0144',
        email: 'meenakshi.s@connecta-demo.example',
        block: AppConstants.blocks[1],
        doorNumber: 'B-108',
        residencyType: 'Owner',
        role: 'Block Rep',
        occupation: 'Home Maker',
        bloodGroup: 'AB+',
        familyCount: 4,
        vehicleNumber: 'TN 38 GH 5510',
        emergencyContactName: 'Karthik Sundaram',
        emergencyContactPhone: '90000 10104',
        notes: 'Coordinates Building B corridor & streetlight checks.',
        isVerified: true,
        isActive: true,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
      Resident(
        id: 'res-108',
        fullName: 'Gopalakrishnan Iyer',
        phone: '90000 10009',
        altPhone: '0422 200 0190',
        block: AppConstants.blocks[1],
        doorNumber: 'B-110',
        residencyType: 'Owner',
        role: 'Volunteer',
        occupation: 'Retired Bank Manager',
        bloodGroup: 'AB-',
        familyCount: 2,
        emergencyContactName: 'Vishnu Iyer',
        emergencyContactPhone: '90000 10109',
        notes: 'Senior citizen contact point for Building B.',
        isVerified: true,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Resident(
        id: 'res-109',
        fullName: 'Pradeep Venkatesh',
        phone: '90000 10005',
        email: 'pradeep.v@connecta-demo.example',
        block: AppConstants.blocks[2],
        doorNumber: 'C-101',
        residencyType: 'Tenant',
        role: 'Resident',
        occupation: 'Software Developer',
        bloodGroup: 'O-',
        familyCount: 2,
        vehicleNumber: 'TN 37 JK 7821',
        emergencyContactName: 'Anitha Venkatesh',
        emergencyContactPhone: '90000 10105',
        notes: 'Moved in recently; lease renewal due in December.',
        isVerified: false,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 6)),
      ),
      Resident(
        id: 'res-110',
        fullName: 'Muthuvel Pandian',
        phone: '90000 10010',
        block: AppConstants.blocks[2],
        doorNumber: 'C-103',
        residencyType: 'Caretaker',
        role: 'Security',
        occupation: 'Gate Supervisor',
        bloodGroup: 'B-',
        familyCount: 2,
        vehicleNumber: 'TN 37 ST 8804',
        emergencyContactName: 'Selvi Pandian',
        emergencyContactPhone: '90000 10110',
        notes: 'Main gate shift coordinator (6 AM - 2 PM).',
        isVerified: true,
        isActive: true,
        updatedAt: now.subtract(const Duration(days: 7)),
      ),
      Resident(
        id: 'res-111',
        fullName: 'Revathi Balasubramanian',
        phone: '90000 10006',
        email: 'revathi.b@connecta-demo.example',
        block: AppConstants.blocks[2],
        doorNumber: 'C-106',
        residencyType: 'Owner',
        role: 'Volunteer',
        occupation: 'Staff Nurse',
        bloodGroup: 'A-',
        familyCount: 4,
        vehicleNumber: 'TN 37 LM 4190',
        emergencyContactName: 'Surya Balasubramanian',
        emergencyContactPhone: '90000 10106',
        notes: 'First-aid volunteer for Building C residents.',
        isVerified: true,
        isActive: true,
        isFavorite: true,
        updatedAt: now.subtract(const Duration(days: 8)),
      ),
      Resident(
        id: 'res-112',
        fullName: 'Harish Chandrasekar',
        phone: '90000 10012',
        email: 'harish.c@connecta-demo.example',
        block: AppConstants.blocks[2],
        doorNumber: 'C-110',
        residencyType: 'Owner',
        role: 'Resident',
        occupation: 'Civil Contractor',
        bloodGroup: 'O+',
        familyCount: 3,
        vehicleNumber: 'TN 37 WX 9045',
        emergencyContactName: 'Bhavani Chandrasekar',
        emergencyContactPhone: '90000 10112',
        notes: 'Flat temporarily unoccupied (travelling).',
        isVerified: true,
        isActive: false,
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
    ];
  }

  static List<CommunityContact> initialContacts() {
    return const <CommunityContact>[
      CommunityContact(
        id: 'cnt-201',
        name: 'Emergency Helpline (Demo)',
        category: 'Emergency',
        roleOrService: 'Police / Fire / Ambulance Reference',
        phone: '112',
        alternatePhone: '108',
        availability: '24 x 7',
        locationNote: 'National emergency number across Coimbatore',
        isEmergency: true,
      ),
      CommunityContact(
        id: 'cnt-202',
        name: 'Main Gate Security Desk',
        category: 'Emergency',
        roleOrService: 'Visitor Log & Night Patrol',
        phone: '90000 20001',
        alternatePhone: '0422 200 0201',
        availability: '24 x 7',
        locationNote: 'Senjerimalai Entrance Arch',
        isEmergency: true,
      ),
      CommunityContact(
        id: 'cnt-203',
        name: 'Senjerimalai Health Clinic (Sample)',
        category: 'Medical',
        roleOrService: 'Primary Medical & First Aid',
        phone: '0422 200 0210',
        availability: 'Mon - Sun, 8 AM - 9 PM',
        locationNote: 'Near Building C Gate',
        isEmergency: true,
      ),
      CommunityContact(
        id: 'cnt-204',
        name: 'Association Secretary Office',
        category: 'Committee',
        roleOrService: 'Directory Updates & Certificates',
        phone: '0422 200 0100',
        alternatePhone: '90000 10002',
        availability: 'Mon - Sat, 9 AM - 6 PM',
        locationNote: 'Community Hall, Building A',
      ),
      CommunityContact(
        id: 'cnt-205',
        name: 'Water Tank & Pump Operator',
        category: 'Utilities',
        roleOrService: 'Morning & Evening Water Supply',
        phone: '90000 20005',
        availability: 'Daily, 5:30 AM - 7:30 PM',
        locationNote: 'Overhead Tank, Building A',
      ),
      CommunityContact(
        id: 'cnt-206',
        name: 'TANGEDCO Local Fault Desk (Sample)',
        category: 'Utilities',
        roleOrService: 'Power Outage & Streetlight Reporting',
        phone: '0422 200 0230',
        availability: '24 x 7',
        locationNote: 'Senjerimalai Feeder Line',
      ),
      CommunityContact(
        id: 'cnt-207',
        name: 'Kumar Electrical Works',
        category: 'Maintenance',
        roleOrService: 'Community Electrician',
        phone: '90000 20007',
        availability: 'Mon - Sat, 8 AM - 8 PM',
        locationNote: 'Serves Buildings A, B & C',
      ),
      CommunityContact(
        id: 'cnt-208',
        name: 'Suresh Plumbing Services',
        category: 'Maintenance',
        roleOrService: 'Community Plumber & Borewell Check',
        phone: '90000 20008',
        availability: 'Daily, 7:30 AM - 7 PM',
        locationNote: 'Serves Buildings A, B & C',
      ),
      CommunityContact(
        id: 'cnt-209',
        name: 'Waste Collection Coordinator',
        category: 'Utilities',
        roleOrService: 'Door-to-Door Segregated Pickup',
        phone: '90000 20009',
        availability: 'Daily, 7 AM - 10:30 AM',
        locationNote: 'Building B Collection Point',
      ),
      CommunityContact(
        id: 'cnt-210',
        name: 'Dr. Priya Medical Store (Sample)',
        category: 'Medical',
        roleOrService: 'Pharmacy & Emergency Medicines',
        phone: '90000 20010',
        availability: 'Daily, 8 AM - 10 PM',
        locationNote: 'Opposite Main Gate',
      ),
    ];
  }

  /// Configures all 3 buildings (10 flats each, 30 flats total):
  /// - Building 1 (A - Hill View): 7 Sold (A-101..A-107), 3 Unsold (A-108..A-110)
  /// - Building 2 (B - Coconut Grove): 8 Sold (B-101..B-108), 2 Unsold (B-109..B-110)
  /// - Building 3 (C - Temple View): 4 Sold (C-101..C-104), 6 Unsold (C-105..C-110)
  /// Owner fields start empty so the administrator enters actual owner details.
  static List<FlatOwnershipRecord> initialFlatOwnership() {
    final now = DateTime.now();
    final records = <FlatOwnershipRecord>[];

    for (final building in ApartmentStructure.buildings) {
      for (var i = 0; i < building.flatNumbers.length; i++) {
        final flat = building.flatNumbers[i];
        final unitCode = building.fullUnitCode(flat);
        final FlatSaleStatus status;
        if (building.code == 'A') {
          status = i < 7 ? FlatSaleStatus.sold : FlatSaleStatus.unsold;
        } else if (building.code == 'B') {
          status = i < 8 ? FlatSaleStatus.sold : FlatSaleStatus.unsold;
        } else if (building.code == 'C') {
          status = i < 4 ? FlatSaleStatus.sold : FlatSaleStatus.unsold;
        } else {
          status = FlatSaleStatus.notConfigured;
        }

        records.add(
          FlatOwnershipRecord(
            unitCode: unitCode,
            buildingCode: building.code,
            flatNumber: flat,
            status: status,
            updatedAt: now,
          ),
        );
      }
    }

    return records;
  }

  /// Separate Rental Building containing 6 houses:
  /// - Houses R-1, R-2, R-3: Occupied (ready for the administrator to manage
  ///   the 3 actual rented family records)
  /// - Houses R-4, R-5, R-6: Vacant
  static List<RentalHouse> initialRentalHouses() {
    final now = DateTime.now();
    return List<RentalHouse>.generate(RentalHouse.totalHouses, (index) {
      final num = index + 1;
      return RentalHouse(
        houseCode: 'R-$num',
        houseNumber: num,
        status: index < 3
            ? RentalHouseStatus.occupied
            : RentalHouseStatus.vacant,
        updatedAt: now,
      );
    });
  }
}
