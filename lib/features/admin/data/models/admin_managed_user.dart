import '../../../auth/domain/entities/app_user.dart';

class AdminManagedUser {
  const AdminManagedUser({
    required this.id,
    required this.displayName,
    required this.identifier,
    required this.role,
    required this.isEnabled,
    required this.isGuest,
    required this.age,
    required this.gender,
  });

  final String id;
  final String displayName;
  final String identifier;
  final UserRole role;
  final bool isEnabled;
  final bool isGuest;
  final int age;
  final ProfileGender gender;

  factory AdminManagedUser.fromMap(String id, Map<String, dynamic> map) {
    return AdminManagedUser(
      id: id,
      displayName: (map['displayName'] as String?)?.trim().isNotEmpty == true
          ? (map['displayName'] as String).trim()
          : 'Unnamed user',
      identifier: (map['identifier'] as String?)?.trim() ?? id,
      role: _roleFromString(map['role'] as String?),
      isEnabled: (map['isEnabled'] as bool?) ?? true,
      isGuest: (map['isGuest'] as bool?) ?? false,
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: _genderFromString(map['gender'] as String?),
    );
  }

  static UserRole _roleFromString(String? value) {
    switch (value) {
      case 'doctor':
        return UserRole.doctor;
      case 'lab_expert':
      case 'labExpert':
        return UserRole.labExpert;
      case 'admin':
        return UserRole.admin;
      case 'patient':
      default:
        return UserRole.patient;
    }
  }

  static ProfileGender _genderFromString(String? value) {
    switch (value) {
      case 'male':
        return ProfileGender.male;
      case 'female':
        return ProfileGender.female;
      case 'preferNotToSay':
      default:
        return ProfileGender.preferNotToSay;
    }
  }
}
