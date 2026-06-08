import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../shared/presentation/widgets/role_page_header_card.dart';
import '../../shared/presentation/widgets/status_badge.dart';
import '../application/doctor_providers.dart';
import '../data/models/doctor_patient.dart';

class DoctorDashboardScreen extends ConsumerStatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  ConsumerState<DoctorDashboardScreen> createState() =>
      _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends ConsumerState<DoctorDashboardScreen> {
  String _query = '';

  Future<void> _refreshData() async {
    ref.invalidate(doctorPatientsProvider);
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    context.go(AppRoute.welcome.path);
  }

  void _openPatient(DoctorPatient patient) {
    context.push(
      doctorPatientDetailsLocation(patient.id),
      extra: DoctorPatientRouteExtra(patient: patient),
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
          appBar: AppBar(title: Text(l10n.doctorDashboard)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (currentUser.role != UserRole.doctor) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.doctorDashboard)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.doctorAccessDenied,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final patientsAsync = ref.watch(doctorPatientsProvider);

    return Directionality(
      textDirection: l10n.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.doctorDashboard),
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
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: ResponsiveContentWrapper(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: AppBreakpoints.pagePaddingFor(context),
              children: [
                if (authState.isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                RolePageHeaderCard(
                  icon: Icons.medical_information_outlined,
                  title: currentUser.displayName,
                  subtitle: l10n.doctorDashboardIntro,
                ),
                const SizedBox(height: 12),
                Card(
                  color: Theme.of(context)
                      .colorScheme
                      .secondaryContainer
                      .withOpacity(0.65),
                  child: ListTile(
                    leading: const Icon(Icons.visibility_outlined),
                    title: Text(l10n.doctorReadOnlyNotice),
                    subtitle: Text(l10n.noDiagnosis),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: l10n.doctorSearchPatientsHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.doctorPatientsTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                patientsAsync.when(
                  data: (patients) {
                    if (patients.isEmpty) {
                      return DashboardInfoCard(
                        icon: Icons.people_outline,
                        message: l10n.doctorNoPatientsFound,
                      );
                    }

                    final filteredPatients = patients.where((patient) {
                      if (_query.isEmpty) {
                        return true;
                      }
                      final haystack = [
                        patient.displayName,
                        patient.identifier,
                      ].join(' ').toLowerCase();
                      return haystack.contains(_query);
                    }).toList();

                    if (filteredPatients.isEmpty) {
                      return DashboardInfoCard(
                        icon: Icons.search_off,
                        message: l10n.doctorNoPatientSearchResults,
                      );
                    }

                    return Column(
                      children: filteredPatients
                          .map(
                            (patient) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _PatientCard(
                                patient: patient,
                                onOpen: () => _openPatient(patient),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                  loading: () => const DashboardLoadingCard(),
                  error: (error, _) => DashboardInfoCard(
                    icon: Icons.error_outline,
                    message: error.toString(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({
    required this.patient,
    required this.onOpen,
  });

  final DoctorPatient patient;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 440;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      child: Text(
                        patient.displayName.isNotEmpty
                            ? patient.displayName.substring(0, 1).toUpperCase()
                            : '?',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.displayName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            patient.identifier,
                            maxLines: compact ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  context.l10n.genderLabel(patient.gender),
                                ),
                              ),
                              StatusBadge(
                                label: patient.isEnabled
                                    ? l10n.doctorPatientEnabled
                                    : l10n.doctorPatientDisabled,
                                color: patient.isEnabled
                                    ? Colors.green
                                    : Theme.of(context).colorScheme.outline,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.folder_open_outlined),
                    label: Text(l10n.doctorOpenPatient),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
