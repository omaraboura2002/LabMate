import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  static const accountDisabledErrorCode = 'account_disabled';

  MockAuthRepository() {
    _seedDemoUsers();
    _bindFirebaseAuth();
  }

  final _controller = StreamController<AppUser?>.broadcast();
  final Map<String, _StoredCredential> _users = {};
  StreamSubscription<firebase_auth.User?>? _firebaseSubscription;
  AppUser? _currentUser;
  _SessionSource? _sessionSource;

  firebase_auth.FirebaseAuth? get _firebaseAuth {
    if (Firebase.apps.isEmpty) {
      return null;
    }
    return firebase_auth.FirebaseAuth.instance;
  }

  FirebaseFirestore? get _firestore {
    if (Firebase.apps.isEmpty) {
      return null;
    }
    return FirebaseFirestore.instance;
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  Future<AppUser> continueAsGuest() async {
    await _clearFirebaseSessionIfNeeded(
      reason: 'continueAsGuest',
    );
    _sessionSource = _SessionSource.local;
    _currentUser = const AppUser(
      id: 'guest',
      displayName: 'Guest User',
      identifier: 'guest',
      role: UserRole.patient,
      age: 0,
      gender: ProfileGender.preferNotToSay,
      isGuest: true,
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> register({
    required String fullName,
    required String identifier,
    required String password,
    required int age,
    required ProfileGender gender,
    required AuthMethod authMethod,
  }) async {
    final firebaseAuth = _firebaseAuth;
    if (authMethod == AuthMethod.email &&
        firebaseAuth != null &&
        identifier.contains('@')) {
      try {
        final credential = await firebaseAuth.createUserWithEmailAndPassword(
          email: identifier.trim(),
          password: password,
        );
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          throw const AuthFailure('Unable to create account');
        }

        await firebaseUser.updateDisplayName(fullName.trim());
        final user = AppUser(
          id: firebaseUser.uid,
          displayName: fullName.trim(),
          identifier: identifier.trim().toLowerCase(),
          role: UserRole.patient,
          age: age,
          gender: gender,
          isGuest: false,
        );
        await _saveUserProfile(user);
        _sessionSource = _SessionSource.firebase;
        _currentUser = user;
        debugPrint(
          'MockAuthRepository: Firebase register succeeded '
          '(firebaseUid=${firebaseUser.uid}, identifier=${user.identifier}).',
        );
        _controller.add(user);
        return user;
      } on firebase_auth.FirebaseAuthException catch (error) {
        throw AuthFailure(error.message ?? 'Unable to create account');
      }
    }

    if (authMethod == AuthMethod.email && identifier.contains('@')) {
      throw const AuthFailure(
        'Firebase Auth is not configured on this platform. Run the app on Android, or add Web/iOS Firebase options first.',
      );
    }

    final normalizedIdentifier = identifier.trim().toLowerCase();
    if (_users.containsKey(normalizedIdentifier)) {
      throw const AuthFailure('Account already exists');
    }

    final user = AppUser(
      id: 'user_${_users.length + 1}',
      displayName: fullName.trim(),
      identifier: normalizedIdentifier,
      role: UserRole.patient,
      age: age,
      gender: gender,
      isGuest: false,
    );

    _users[normalizedIdentifier] = _StoredCredential(
      user: user,
      password: password,
      authMethod: authMethod,
    );
    await _clearFirebaseSessionIfNeeded(
      reason: 'local register fallback',
    );
    _sessionSource = _SessionSource.local;
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AppUser> signIn({
    required String identifier,
    required String password,
  }) async {
    final normalizedIdentifier = identifier.trim().toLowerCase();
    final localStored = _users[normalizedIdentifier];
    final firebaseAuth = _firebaseAuth;
    if (firebaseAuth != null && identifier.contains('@')) {
      try {
        final credential = await firebaseAuth.signInWithEmailAndPassword(
          email: identifier.trim(),
          password: password,
        );
        final firebaseUser = credential.user;
        if (firebaseUser == null) {
          throw const AuthFailure('Unable to sign in');
        }

        final user = await _buildUserFromFirebase(firebaseUser);
        await _ensureFirebaseUserIsEnabled(firebaseUser.uid);
        _sessionSource = _SessionSource.firebase;
        _currentUser = user;
        debugPrint(
          'MockAuthRepository: Firebase sign-in succeeded '
          '(firebaseUid=${firebaseUser.uid}, identifier=${user.identifier}).',
        );
        _controller.add(user);
        return user;
      } on firebase_auth.FirebaseAuthException catch (error) {
        if (_shouldUseLocalFallback(error.code) &&
            localStored != null &&
            localStored.password == password) {
          await _clearFirebaseSessionIfNeeded(
            reason: 'local demo sign-in fallback',
          );
          _sessionSource = _SessionSource.local;
          _currentUser = localStored.user;
          debugPrint(
            'MockAuthRepository: falling back to local demo sign-in '
            '(identifier=${localStored.user.identifier}, firebaseErrorCode=${error.code}).',
          );
          _controller.add(_currentUser);
          return localStored.user;
        }
        throw AuthFailure(error.message ?? 'Incorrect credentials');
      }
    }

    if (identifier.contains('@') && firebaseAuth == null) {
      throw const AuthFailure(
        'Firebase Auth is not configured on this platform. Run the app on Android, or add Web/iOS Firebase options first.',
      );
    }

    if (localStored != null && localStored.password == password) {
      await _clearFirebaseSessionIfNeeded(
        reason: 'local sign-in',
      );
      _sessionSource = _SessionSource.local;
      _currentUser = localStored.user;
      debugPrint(
        'MockAuthRepository: local sign-in succeeded '
        '(identifier=${localStored.user.identifier}).',
      );
      _controller.add(_currentUser);
      return localStored.user;
    }

    throw const AuthFailure('Incorrect credentials');
  }

  @override
  Future<void> signOut() async {
    if (_firebaseAuth != null && _firebaseAuth!.currentUser != null) {
      debugPrint(
        'MockAuthRepository: signing out Firebase session '
        '(firebaseUid=${_firebaseAuth!.currentUser?.uid}).',
      );
      await _firebaseAuth!.signOut();
    }

    _sessionSource = null;
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<AppUser> updateProfile({
    required int age,
    required ProfileGender gender,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthFailure('No active session');
    }

    final updatedUser = user.copyWith(age: age, gender: gender);
    _currentUser = updatedUser;

    if (_sessionSource == _SessionSource.firebase) {
      await _saveUserProfile(updatedUser);
    } else if (!updatedUser.isGuest) {
      final stored = _users[updatedUser.identifier];
      if (stored != null) {
        _users[updatedUser.identifier] = stored.copyWith(user: updatedUser);
      }
    }

    _controller.add(updatedUser);
    return updatedUser;
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const AuthFailure('Please enter a valid email address.');
    }

    final firebaseAuth = _firebaseAuth;
    if (firebaseAuth == null) {
      throw const AuthFailure(
        'Firebase Auth is not configured on this platform. Run the app on Android, or add Web/iOS Firebase options first.',
      );
    }

    try {
      await firebaseAuth.sendPasswordResetEmail(email: normalizedEmail);
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw AuthFailure(
        error.message ?? 'Unable to send reset email right now.',
      );
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthFailure('No active session');
    }
    if (user.isGuest) {
      throw const AuthFailure('Guest users cannot change password.');
    }

    if (_sessionSource == _SessionSource.firebase) {
      final firebaseAuth = _firebaseAuth;
      final firebaseUser = firebaseAuth?.currentUser;
      if (firebaseUser == null) {
        throw const AuthFailure('No active Firebase session');
      }

      final email = firebaseUser.email?.trim().toLowerCase();
      final supportsPassword = firebaseUser.providerData.any(
        (provider) => provider.providerId == 'password',
      );
      if (!supportsPassword || email == null || email.isEmpty) {
        throw const AuthFailure(
          'Password changes are only available for email/password accounts.',
        );
      }

      try {
        final credential = firebase_auth.EmailAuthProvider.credential(
          email: email,
          password: currentPassword,
        );
        await firebaseUser.reauthenticateWithCredential(credential);
        await firebaseUser.updatePassword(newPassword);
        return;
      } on firebase_auth.FirebaseAuthException catch (error) {
        throw AuthFailure(
          error.message ?? 'Unable to change password right now.',
        );
      }
    }

    final normalizedIdentifier = user.identifier.toLowerCase();
    final stored = _users[normalizedIdentifier];
    if (stored == null) {
      throw const AuthFailure('Account record was not found.');
    }
    if (stored.password != currentPassword) {
      throw const AuthFailure('Current password is incorrect.');
    }

    _users[normalizedIdentifier] = stored.copyWith(password: newPassword);
  }

  void _bindFirebaseAuth() {
    final firebaseAuth = _firebaseAuth;
    if (firebaseAuth == null) {
      return;
    }

    _firebaseSubscription =
        firebaseAuth.authStateChanges().listen((firebaseUser) async {
      if (firebaseUser == null) {
        if (_sessionSource == _SessionSource.firebase) {
          _sessionSource = null;
          _currentUser = null;
          _controller.add(null);
        }
        return;
      }

      try {
        final user = await _buildUserFromFirebase(firebaseUser);
        await _ensureFirebaseUserIsEnabled(firebaseUser.uid);
        _sessionSource = _SessionSource.firebase;
        _currentUser = user;
        _controller.add(user);
      } on AuthFailure catch (error) {
        if (error.message == accountDisabledErrorCode) {
          debugPrint(
            'MockAuthRepository: blocked disabled Firebase account '
            '(firebaseUid=${firebaseUser.uid}).',
          );
          await firebaseAuth.signOut();
          _sessionSource = null;
          _currentUser = null;
          _controller.add(null);
          return;
        }
        rethrow;
      }
    });
  }

  Future<AppUser> _buildUserFromFirebase(
      firebase_auth.User firebaseUser) async {
    final firestore = _firestore;
    final identifier = firebaseUser.email?.trim().toLowerCase() ??
        firebaseUser.phoneNumber ??
        firebaseUser.uid;

    if (firestore == null) {
      return AppUser(
        id: firebaseUser.uid,
        displayName: firebaseUser.displayName ?? 'LabMate User',
        identifier: identifier,
        role: UserRole.patient,
        age: 0,
        gender: ProfileGender.preferNotToSay,
        isGuest: false,
      );
    }

    final docRef = firestore.collection('users').doc(firebaseUser.uid);
    final snapshot = await docRef.get();
    if (!snapshot.exists) {
      final fallbackUser = AppUser(
        id: firebaseUser.uid,
        displayName: firebaseUser.displayName ?? 'LabMate User',
        identifier: identifier,
        role: UserRole.patient,
        age: 0,
        gender: ProfileGender.preferNotToSay,
        isGuest: false,
      );
      await _saveUserProfile(fallbackUser);
      return fallbackUser;
    }

    final data = snapshot.data() ?? <String, dynamic>{};
    return AppUser(
      id: firebaseUser.uid,
      displayName: (data['displayName'] as String?) ??
          firebaseUser.displayName ??
          'LabMate User',
      identifier: (data['identifier'] as String?) ?? identifier,
      role: _roleFromString(data['role'] as String?),
      age: (data['age'] as num?)?.toInt() ?? 0,
      gender: _genderFromString(data['gender'] as String?),
      isGuest: false,
    );
  }

  Future<void> _saveUserProfile(AppUser user) async {
    final firestore = _firestore;
    if (firestore == null) {
      return;
    }

    await firestore.collection('users').doc(user.id).set({
      'displayName': user.displayName,
      'identifier': user.identifier,
      'role': user.role.name,
      'age': user.age,
      'gender': user.gender.name,
      'isGuest': user.isGuest,
      'isEnabled': true,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _ensureFirebaseUserIsEnabled(String userId) async {
    final firestore = _firestore;
    if (firestore == null) {
      return;
    }

    final snapshot = await firestore.collection('users').doc(userId).get();
    final data = snapshot.data();
    final isEnabled = (data?['isEnabled'] as bool?) ?? true;
    if (!isEnabled) {
      throw const AuthFailure(accountDisabledErrorCode);
    }
  }

  void _seedDemoUsers() {
    final demoUsers = [
      _StoredCredential(
        user: const AppUser(
          id: 'patient_1',
          displayName: 'Nour Patient',
          identifier: 'patient@labmate.app',
          role: UserRole.patient,
          age: 27,
          gender: ProfileGender.female,
          isGuest: false,
        ),
        password: 'patient123',
        authMethod: AuthMethod.email,
      ),
      _StoredCredential(
        user: const AppUser(
          id: 'doctor_1',
          displayName: 'Dr. Sami',
          identifier: 'doctor@labmate.app',
          role: UserRole.doctor,
          age: 42,
          gender: ProfileGender.male,
          isGuest: false,
        ),
        password: 'doctor123',
        authMethod: AuthMethod.email,
      ),
      _StoredCredential(
        user: const AppUser(
          id: 'lab_1',
          displayName: 'Maya Lab',
          identifier: 'expert@labmate.app',
          role: UserRole.labExpert,
          age: 35,
          gender: ProfileGender.female,
          isGuest: false,
        ),
        password: 'expert123',
        authMethod: AuthMethod.email,
      ),
      _StoredCredential(
        user: const AppUser(
          id: 'admin_1',
          displayName: 'Admin Karim',
          identifier: 'admin@labmate.app',
          role: UserRole.admin,
          age: 38,
          gender: ProfileGender.male,
          isGuest: false,
        ),
        password: 'admin123',
        authMethod: AuthMethod.email,
      ),
      _StoredCredential(
        user: const AppUser(
          id: 'patient_phone_1',
          displayName: 'Rana Mobile',
          identifier: '+962700000000',
          role: UserRole.patient,
          age: 31,
          gender: ProfileGender.female,
          isGuest: false,
        ),
        password: 'mobile123',
        authMethod: AuthMethod.phone,
      ),
    ];

    for (final credential in demoUsers) {
      _users[credential.user.identifier.toLowerCase()] = credential;
    }
  }

  UserRole _roleFromString(String? value) {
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

  ProfileGender _genderFromString(String? value) {
    return ProfileGender.values.firstWhere(
      (gender) => gender.name == value,
      orElse: () => ProfileGender.preferNotToSay,
    );
  }

  bool _shouldUseLocalFallback(String errorCode) {
    return errorCode == 'user-not-found' ||
        errorCode == 'invalid-credential' ||
        errorCode == 'invalid-email';
  }

  Future<void> _clearFirebaseSessionIfNeeded({
    required String reason,
  }) async {
    final firebaseAuth = _firebaseAuth;
    final firebaseUser = firebaseAuth?.currentUser;
    if (firebaseAuth == null || firebaseUser == null) {
      return;
    }

    debugPrint(
      'MockAuthRepository: clearing existing Firebase session before $reason '
      '(firebaseUid=${firebaseUser.uid}).',
    );
    await firebaseAuth.signOut();
  }
}

class _StoredCredential {
  const _StoredCredential({
    required this.user,
    required this.password,
    required this.authMethod,
  });

  final AppUser user;
  final String password;
  final AuthMethod authMethod;

  _StoredCredential copyWith({
    AppUser? user,
    String? password,
  }) {
    return _StoredCredential(
      user: user ?? this.user,
      password: password ?? this.password,
      authMethod: authMethod,
    );
  }
}

enum _SessionSource { firebase, local }

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}
