import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/widgets/dashboard_section_title.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../shared/presentation/widgets/role_page_header_card.dart';
import '../application/admin_providers.dart';
import '../data/models/admin_app_settings.dart';
import '../data/models/admin_managed_user.dart';
import '../data/repositories/admin_repository.dart';
import 'widgets/admin_dashboard_sections.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final Set<String> _busyUserIds = <String>{};
  bool _isSavingSettings = false;

  Future<void> _refreshData() async {
    ref.invalidate(adminStatsProvider);
    ref.invalidate(adminUsersProvider);
    ref.invalidate(adminLogsProvider);
    ref.invalidate(adminSettingsProvider);
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    context.go(AppRoute.welcome.path);
  }

  Future<void> _updateUserRole({
    required AppUser adminUser,
    required AdminManagedUser targetUser,
    required UserRole role,
  }) async {
    if (_busyUserIds.contains(targetUser.id)) {
      return;
    }

    setState(() {
      _busyUserIds.add(targetUser.id);
    });

    try {
      await ref.read(adminRepositoryProvider).updateUserRole(
            adminId: adminUser.id,
            adminName: adminUser.displayName,
            userId: targetUser.id,
            role: role,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminRoleUpdated)),
      );
    } on AdminRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyUserIds.remove(targetUser.id);
        });
      }
    }
  }

  Future<void> _updateUserEnabled({
    required AppUser adminUser,
    required AdminManagedUser targetUser,
    required bool isEnabled,
  }) async {
    if (_busyUserIds.contains(targetUser.id)) {
      return;
    }

    setState(() {
      _busyUserIds.add(targetUser.id);
    });

    try {
      await ref.read(adminRepositoryProvider).updateUserEnabled(
            adminId: adminUser.id,
            adminName: adminUser.displayName,
            userId: targetUser.id,
            isEnabled: isEnabled,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminStatusUpdated)),
      );
    } on AdminRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyUserIds.remove(targetUser.id);
        });
      }
    }
  }

  Future<void> _updateSettings({
    required AppUser adminUser,
    required AdminAppSettings settings,
  }) async {
    if (_isSavingSettings) {
      return;
    }

    setState(() {
      _isSavingSettings = true;
    });

    try {
      await ref.read(adminRepositoryProvider).updateSettings(
            adminId: adminUser.id,
            adminName: adminUser.displayName,
            settings: settings,
          );
      ref.invalidate(adminSettingsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminSettingsSaved)),
      );
    } on AdminRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSavingSettings = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message.isEmpty ? context.l10n.adminActionFailed : message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final currentUser = authState.user;

    if (currentUser == null) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.adminDashboard)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (currentUser.role != UserRole.admin) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.adminDashboard)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.adminAccessDenied,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final statsAsync = ref.watch(adminStatsProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final logsAsync = ref.watch(adminLogsProvider);
    final settingsAsync = ref.watch(adminSettingsProvider);

    return Directionality(
      textDirection: l10n.textDirection,
      child: DefaultTabController(
        length: 4,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.adminDashboard),
            actions: [
              IconButton(
                onPressed: _refreshData,
                icon: const Icon(Icons.refresh),
                tooltip: l10n.refreshData,
              ),
              IconButton(
                onPressed: authState.isLoading ? null : _signOut,
                icon: const Icon(Icons.logout),
                tooltip: l10n.logout,
              ),
            ],
          ),
          body: Column(
            children: [
              if (authState.isLoading)
                const LinearProgressIndicator(minHeight: 2),
              ResponsiveContentWrapper(
                padding: AppBreakpoints.pagePaddingFor(
                  context,
                  top: 16,
                  bottom: 12,
                ),
                child: RolePageHeaderCard(
                  icon: Icons.admin_panel_settings_outlined,
                  title: currentUser.displayName,
                  subtitle: l10n.adminDashboardIntro,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: l10n.overview),
                    Tab(text: l10n.adminUsersTitle),
                    Tab(text: l10n.adminLogsTitle),
                    Tab(text: l10n.adminSettingsTitle),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    RefreshIndicator(
                      onRefresh: _refreshData,
                      child: ResponsiveContentWrapper(
                        padding: EdgeInsets.zero,
                        child: ListView(
                          padding: AppBreakpoints.pagePaddingFor(context),
                          children: [
                            DashboardSectionTitle(title: l10n.adminStatistics),
                            const SizedBox(height: 8),
                            statsAsync.when(
                              data: (stats) => AdminStatsGrid(stats: stats),
                              loading: () => const DashboardLoadingCard(),
                              error: (error, _) => DashboardErrorCard(
                                title: l10n.adminStatistics,
                                message: error.toString(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _refreshData,
                      child: ResponsiveContentWrapper(
                        padding: EdgeInsets.zero,
                        child: ListView(
                          padding: AppBreakpoints.pagePaddingFor(context),
                          children: [
                            DashboardSectionTitle(title: l10n.adminUsersTitle),
                            const SizedBox(height: 8),
                            usersAsync.when(
                              data: (users) {
                                if (users.isEmpty) {
                                  return DashboardEmptyCard(
                                    message: l10n.adminNoUsersFound,
                                  );
                                }

                                return Column(
                                  children: users
                                      .map(
                                        (user) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 12),
                                          child: AdminUserManagementCard(
                                            user: user,
                                            isBusy: _busyUserIds.contains(user.id),
                                            isCurrentAdmin:
                                                user.id == currentUser.id,
                                            onRoleChanged: (role) =>
                                                _updateUserRole(
                                              adminUser: currentUser,
                                              targetUser: user,
                                              role: role,
                                            ),
                                            onEnabledChanged: (isEnabled) =>
                                                _updateUserEnabled(
                                              adminUser: currentUser,
                                              targetUser: user,
                                              isEnabled: isEnabled,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                              loading: () => const DashboardLoadingCard(),
                              error: (error, _) => DashboardErrorCard(
                                title: l10n.adminUsersTitle,
                                message: error.toString(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _refreshData,
                      child: ResponsiveContentWrapper(
                        padding: EdgeInsets.zero,
                        child: ListView(
                          padding: AppBreakpoints.pagePaddingFor(context),
                          children: [
                            DashboardSectionTitle(title: l10n.adminLogsTitle),
                            const SizedBox(height: 8),
                            logsAsync.when(
                              data: (logs) {
                                if (logs.isEmpty) {
                                  return DashboardEmptyCard(
                                    message: l10n.adminNoLogsFound,
                                  );
                                }
                                return Column(
                                  children: logs
                                      .map(
                                        (entry) => Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 12),
                                          child: AdminLogCard(entry: entry),
                                        ),
                                      )
                                      .toList(),
                                );
                              },
                              loading: () => const DashboardLoadingCard(),
                              error: (error, _) => DashboardErrorCard(
                                title: l10n.adminLogsTitle,
                                message: error.toString(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    RefreshIndicator(
                      onRefresh: _refreshData,
                      child: ResponsiveContentWrapper(
                        padding: EdgeInsets.zero,
                        child: ListView(
                          padding: AppBreakpoints.pagePaddingFor(context),
                          children: [
                            DashboardSectionTitle(
                              title: l10n.adminSettingsTitle,
                            ),
                            const SizedBox(height: 8),
                            settingsAsync.when(
                              data: (settings) => AdminSettingsPanel(
                                settings: settings,
                                isSaving: _isSavingSettings,
                                onGuestModeChanged: (value) {
                                  _updateSettings(
                                    adminUser: currentUser,
                                    settings: AdminAppSettings(
                                      guestModeEnabled: value,
                                      maintenanceMode: settings.maintenanceMode,
                                    ),
                                  );
                                },
                                onMaintenanceChanged: (value) {
                                  _updateSettings(
                                    adminUser: currentUser,
                                    settings: AdminAppSettings(
                                      guestModeEnabled:
                                          settings.guestModeEnabled,
                                      maintenanceMode: value,
                                    ),
                                  );
                                },
                              ),
                              loading: () => const DashboardLoadingCard(),
                              error: (error, _) => DashboardErrorCard(
                                title: l10n.adminSettingsTitle,
                                message: error.toString(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
