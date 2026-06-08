import '../entities/app_user.dart';

abstract class AuthRepository {
  AppUser? get currentUser;

  Stream<AppUser?> authStateChanges();

  Future<AppUser> signIn({
    required String identifier,
    required String password,
  });

  Future<AppUser> register({
    required String fullName,
    required String identifier,
    required String password,
    required int age,
    required ProfileGender gender,
    required AuthMethod authMethod,
  });

  Future<AppUser> continueAsGuest();

  Future<AppUser> updateProfile({
    required int age,
    required ProfileGender gender,
  });

  Future<void> sendPasswordResetEmail({
    required String email,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> signOut();
}
