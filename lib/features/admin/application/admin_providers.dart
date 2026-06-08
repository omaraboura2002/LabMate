import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/admin_app_settings.dart';
import '../data/models/admin_dashboard_stats.dart';
import '../data/models/admin_log_entry.dart';
import '../data/models/admin_managed_user.dart';
import '../data/repositories/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository();
});

final adminUsersProvider =
    StreamProvider.autoDispose<List<AdminManagedUser>>((ref) {
  return ref.watch(adminRepositoryProvider).watchUsers();
});

final adminStatsProvider =
    FutureProvider.autoDispose<AdminDashboardStats>((ref) {
  return ref.watch(adminRepositoryProvider).fetchStats();
});

final adminLogsProvider =
    StreamProvider.autoDispose<List<AdminLogEntry>>((ref) {
  return ref.watch(adminRepositoryProvider).watchLogs();
});

final adminSettingsProvider =
    StreamProvider.autoDispose<AdminAppSettings>((ref) {
  return ref.watch(adminRepositoryProvider).watchSettings();
});
