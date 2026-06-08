import '../../../auth/domain/entities/app_user.dart';

class DoctorPatient {
  const DoctorPatient({
    required this.id,
    required this.displayName,
    required this.identifier,
    required this.age,
    required this.gender,
    required this.isEnabled,
  });

  final String id;
  final String displayName;
  final String identifier;
  final int age;
  final ProfileGender gender;
  final bool isEnabled;

  factory DoctorPatient.fromMap(String id, Map<String, dynamic> map) {
    return DoctorPatient(
      id: id,
      displayName: (map['displayName'] as String?)?.trim().isNotEmpty == true
          ? (map['displayName'] as String).trim()
          : 'Unnamed patient',
      identifier: (map['identifier'] as String?)?.trim() ?? id,
      age: (map['age'] as num?)?.toInt() ?? 0,
      gender: _genderFromString(map['gender'] as String?),
      isEnabled: (map['isEnabled'] as bool?) ?? true,
    );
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
