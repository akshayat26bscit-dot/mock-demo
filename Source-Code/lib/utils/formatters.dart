import '../core/app_constants.dart';
import '../models/resident.dart';

abstract final class Formatters {
  static String initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String relativeDate(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(date);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    final day = date.day.toString().padLeft(2, '0');
    final month = _monthNames[date.month - 1];
    return '$day $month ${date.year}';
  }

  static String fullDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = _monthNames[date.month - 1];
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day $month ${date.year}, $hour12:$minute $period';
  }

  static String residentShareCard(
    Resident resident, {
    bool includePhones = true,
  }) {
    final lines = <String>[
      '${AppConstants.appName} (${AppConstants.location})',
      'Name: ${resident.fullName}',
      'Unit: ${resident.unitLabel}',
      'Type / Role: ${resident.residencyType} · ${resident.role}',
      if (includePhones) 'Phone: ${resident.phone}',
    ];
    if (includePhones && resident.altPhone.isNotEmpty) {
      lines.add('Alt Phone: ${resident.altPhone}');
    }
    if (includePhones && resident.email.isNotEmpty) {
      lines.add('Email: ${resident.email}');
    }
    if (resident.occupation.isNotEmpty) {
      lines.add('Occupation: ${resident.occupation}');
    }
    if (resident.bloodGroup.isNotEmpty) {
      lines.add('Blood Group: ${resident.bloodGroup}');
    }
    lines.add('Family Members: ${resident.familyCount}');
    if (resident.vehicleNumber.isNotEmpty) {
      lines.add('Vehicle: ${resident.vehicleNumber}');
    }
    if (includePhones &&
        (resident.emergencyContactName.isNotEmpty ||
            resident.emergencyContactPhone.isNotEmpty)) {
      final ec = [resident.emergencyContactName, resident.emergencyContactPhone]
          .where((part) => part.isNotEmpty)
          .join(' - ');
      lines.add('Emergency Contact: $ec');
    }
    lines.add('Status: ${resident.isActive ? 'Active' : 'Inactive'} · '
        '${resident.isVerified ? 'Verified' : 'Pending verification'}');
    return lines.join('\n');
  }

  static const List<String> _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
}
