enum UserRole { patient, doctor, labExpert, admin }

enum ProfileGender { male, female, preferNotToSay }

enum AuthMethod { email, phone }

class AppUser {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.identifier,
    required this.role,
    required this.age,
    required this.gender,
    required this.isGuest,
  });

  final String id;
  final String displayName;
  final String identifier;
  final UserRole role;
  final int age;
  final ProfileGender gender;
  final bool isGuest;

  AppUser copyWith({
    String? displayName,
    String? identifier,
    UserRole? role,
    int? age,
    ProfileGender? gender,
    bool? isGuest,
  }) {
    return AppUser(
      id: id,
      displayName: displayName ?? this.displayName,
      identifier: identifier ?? this.identifier,
      role: role ?? this.role,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}
