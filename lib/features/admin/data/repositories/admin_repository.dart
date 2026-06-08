import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';
import '../models/admin_app_settings.dart';
import '../models/admin_dashboard_stats.dart';
import '../models/admin_log_entry.dart';
import '../models/admin_managed_user.dart';

class AdminRepository {
  static const _usersCollection = 'users';
  static const _labResultsCollection = 'lab_results';
  static const _medicalTestsCollection = 'medical_tests';
  static const _logsCollection = 'logs';
  static const _settingsCollection = 'settings';
  static const _appSettingsDoc = 'app';

  bool get isAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Stream<List<AdminManagedUser>> watchUsers() {
    if (!isAvailable) {
      return Stream.error(
        const AdminRepositoryException(
          'Firebase is not available on this platform.',
        ),
      );
    }

    return _firestore.collection(_usersCollection).snapshots().map((snapshot) {
      final users = snapshot.docs
          .map((doc) => AdminManagedUser.fromMap(doc.id, doc.data()))
          .toList();
      users.sort(
        (left, right) => left.displayName
            .toLowerCase()
            .compareTo(right.displayName.toLowerCase()),
      );
      return users;
    });
  }

  Future<AdminDashboardStats> fetchStats() async {
    if (!isAvailable) {
      throw const AdminRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    final usersSnapshot = await _firestore.collection(_usersCollection).get();
    final labResultsSnapshot =
        await _firestore.collection(_labResultsCollection).get();
    final medicalTestsSnapshot =
        await _firestore.collection(_medicalTestsCollection).get();
    final criticalSnapshot = await _firestore
        .collection(_labResultsCollection)
        .where('isCritical', isEqualTo: true)
        .get();

    return AdminDashboardStats(
      totalUsers: usersSnapshot.size,
      totalLabResults: labResultsSnapshot.size,
      totalMedicalTests: medicalTestsSnapshot.size,
      criticalResultsCount: criticalSnapshot.size,
    );
  }

  Stream<List<AdminLogEntry>> watchLogs() {
    if (!isAvailable) {
      return Stream.value(const []);
    }

    return _firestore
        .collection(_logsCollection)
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AdminLogEntry.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<AdminAppSettings> watchSettings() {
    if (!isAvailable) {
      return Stream.value(const AdminAppSettings.defaults());
    }

    return _firestore
        .collection(_settingsCollection)
        .doc(_appSettingsDoc)
        .snapshots()
        .map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return const AdminAppSettings.defaults();
      }
      return AdminAppSettings.fromMap(data);
    });
  }

  Future<void> updateUserRole({
    required String adminId,
    required String adminName,
    required String userId,
    required UserRole role,
  }) async {
    if (!isAvailable) {
      throw const AdminRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    await _firestore.collection(_usersCollection).doc(userId).set({
      'role': role.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _writeLog(
      adminId: adminId,
      adminName: adminName,
      action: 'role_updated',
      details: 'Changed role for user $userId to ${role.name}.',
    );
  }

  Future<void> updateUserEnabled({
    required String adminId,
    required String adminName,
    required String userId,
    required bool isEnabled,
  }) async {
    if (!isAvailable) {
      throw const AdminRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    await _firestore.collection(_usersCollection).doc(userId).set({
      'isEnabled': isEnabled,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _writeLog(
      adminId: adminId,
      adminName: adminName,
      action: isEnabled ? 'user_enabled' : 'user_disabled',
      details:
          '${isEnabled ? 'Enabled' : 'Disabled'} account for user $userId.',
    );
  }

  Future<void> updateSettings({
    required String adminId,
    required String adminName,
    required AdminAppSettings settings,
  }) async {
    if (!isAvailable) {
      throw const AdminRepositoryException(
        'Firebase is not available on this platform.',
      );
    }

    await _firestore.collection(_settingsCollection).doc(_appSettingsDoc).set({
      'guestModeEnabled': settings.guestModeEnabled,
      'maintenanceMode': settings.maintenanceMode,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await _writeLog(
      adminId: adminId,
      adminName: adminName,
      action: 'settings_updated',
      details:
          'Updated settings: guestModeEnabled=${settings.guestModeEnabled}, maintenanceMode=${settings.maintenanceMode}.',
    );
  }

  Future<void> _writeLog({
    required String adminId,
    required String adminName,
    required String action,
    required String details,
  }) async {
    try {
      await _firestore.collection(_logsCollection).add({
        'action': action,
        'adminId': adminId,
        'actorName': adminName,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('AdminRepository: failed to write log entry: $error');
    }
  }
}

class AdminRepositoryException implements Exception {
  const AdminRepositoryException(this.message);

  final String message;
}
