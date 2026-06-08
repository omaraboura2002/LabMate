import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/entities/app_user.dart';
import '../../medical_tests/application/medical_reference_providers.dart';
import '../../medical_tests/domain/entities/medical_test_definition.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/dialogs/confirm_action_dialog.dart';
import '../../shared/presentation/widgets/dashboard_section_title.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../shared/presentation/widgets/role_page_header_card.dart';
import '../application/lab_expert_providers.dart';
import '../data/models/lab_expert_test_draft.dart';
import '../data/repositories/lab_expert_repository.dart';
import 'widgets/lab_expert_filter_bar.dart';
import 'widgets/lab_expert_stats_row.dart';
import 'widgets/lab_expert_test_card.dart';
import 'widgets/lab_expert_test_editor_sheet.dart';

class LabExpertDashboardScreen extends ConsumerStatefulWidget {
  const LabExpertDashboardScreen({super.key});

  @override
  ConsumerState<LabExpertDashboardScreen> createState() =>
      _LabExpertDashboardScreenState();
}

class _LabExpertDashboardScreenState
    extends ConsumerState<LabExpertDashboardScreen> {
  final Set<String> _busyTestIds = <String>{};
  String _query = '';
  LabExpertFilter _filter = LabExpertFilter.all;
  bool _isSavingDraft = false;

  Future<void> _refreshData() async {
    ref.invalidate(labExpertMedicalTestsProvider);
    ref.invalidate(medicalTestsProvider);
  }

  Future<void> _signOut() async {
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) {
      return;
    }
    context.go(AppRoute.welcome.path);
  }

  Future<void> _openCreateEditor(AppUser actor) async {
    final draft = await showLabExpertTestEditorSheet(
      context: context,
      draft: LabExpertTestDraft.empty(),
    );
    if (draft == null) {
      return;
    }

    await _saveDraft(actor: actor, draft: draft);
  }

  Future<void> _openEditEditor({
    required AppUser actor,
    required MedicalTestDefinition test,
  }) async {
    if (_busyTestIds.contains(test.id) || _isSavingDraft) {
      return;
    }

    setState(() {
      _busyTestIds.add(test.id);
    });

    try {
      final firestoreDraft =
          await ref.read(labExpertRepositoryProvider).fetchDraft(test.id);
      final fallbackReference = firestoreDraft == null
          ? await ref
              .read(medicalReferenceRepositoryProvider)
              .fetchMedicalTestReference(test.id)
          : null;
      final editableDraft = firestoreDraft ??
          (fallbackReference != null
              ? LabExpertTestDraft.fromReference(fallbackReference).copyWith(
                  active: test.active,
                )
              : LabExpertTestDraft(
                  id: test.id,
                  name: test.name,
                  category: test.category,
                  sampleType: test.sampleType,
                  unit: test.unit,
                  fastingRequired: test.fastingRequired,
                  fastingHours: test.fastingDurationHours,
                  preparationInstructions: const <String>[],
                  foodRestrictions: const <String>[],
                  medicationRestrictions: const <String>[],
                  otherRestrictions: const <String>[],
                  normalMin: null,
                  normalMax: null,
                  criticalLow: null,
                  criticalHigh: null,
                  lowExplanation: '',
                  highExplanation: '',
                  dietAdvice: const <String>[],
                  physicalActivityAdvice: const <String>[],
                  generalLifestyleAdvice: const <String>[],
                  active: test.active,
                  isPanelTest: test.unit.toLowerCase() == 'panel',
                ));

      final updatedDraft = await showLabExpertTestEditorSheet(
        context: context,
        draft: editableDraft,
      );
      if (updatedDraft == null) {
        return;
      }

      await _saveDraft(actor: actor, draft: updatedDraft);
    } on LabExpertRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyTestIds.remove(test.id);
        });
      }
    }
  }

  Future<void> _saveDraft({
    required AppUser actor,
    required LabExpertTestDraft draft,
  }) async {
    if (_isSavingDraft) {
      return;
    }

    setState(() {
      _isSavingDraft = true;
    });

    try {
      final savedId = await ref.read(labExpertRepositoryProvider).saveMedicalTest(
            actor: actor,
            draft: draft,
          );
      ref.invalidate(labExpertMedicalTestsProvider);
      ref.invalidate(medicalTestsProvider);
      ref.invalidate(medicalTestCatalogProvider(true));
      ref.invalidate(medicalTestReferenceProvider(savedId));

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            draft.id == null
                ? context.l10n.labExpertTestAdded
                : context.l10n.labExpertTestUpdated,
          ),
        ),
      );
    } on LabExpertRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSavingDraft = false;
        });
      }
    }
  }

  Future<void> _toggleActive({
    required AppUser actor,
    required MedicalTestDefinition test,
  }) async {
    if (_busyTestIds.contains(test.id) || _isSavingDraft) {
      return;
    }

    final shouldDeactivate = test.active;
    final confirmed = await showConfirmActionDialog(
      context: context,
      title: shouldDeactivate
          ? context.l10n.labExpertDeactivateTitle
          : context.l10n.labExpertActivateTitle,
      message: shouldDeactivate
          ? context.l10n.labExpertDeactivateMessage
          : context.l10n.labExpertActivateMessage,
      confirmLabel: shouldDeactivate
          ? context.l10n.labExpertDeactivate
          : context.l10n.labExpertActivate,
      cancelLabel: context.l10n.cancel,
    );

    if (!confirmed) {
      return;
    }

    setState(() {
      _busyTestIds.add(test.id);
    });

    try {
      await ref.read(labExpertRepositoryProvider).setMedicalTestActive(
            actor: actor,
            test: test,
            isActive: !test.active,
          );
      ref.invalidate(labExpertMedicalTestsProvider);
      ref.invalidate(medicalTestsProvider);
      ref.invalidate(medicalTestCatalogProvider(true));
      ref.invalidate(medicalTestReferenceProvider(test.id));

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.labExpertStatusUpdated)),
      );
    } on LabExpertRepositoryException catch (error) {
      _showError(error.message);
    } catch (error) {
      _showError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _busyTestIds.remove(test.id);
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
          message.isEmpty ? context.l10n.labExpertActionFailed : message,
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
          appBar: AppBar(title: Text(l10n.labExpertDashboard)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (currentUser.role != UserRole.labExpert) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.labExpertDashboard)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.labExpertAccessDenied,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    final testsAsync = ref.watch(labExpertMedicalTestsProvider);

    return Directionality(
      textDirection: l10n.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.labExpertDashboard),
          actions: [
            IconButton(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.refreshData,
            ),
            IconButton(
              onPressed: () => _openCreateEditor(currentUser),
              icon: const Icon(Icons.add_circle_outline),
              tooltip: l10n.labExpertAddTest,
            ),
            IconButton(
              onPressed: authState.isLoading ? null : _signOut,
              icon: const Icon(Icons.logout),
              tooltip: l10n.logout,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _isSavingDraft ? null : () => _openCreateEditor(currentUser),
          icon: const Icon(Icons.add),
          label: Text(l10n.labExpertAddTest),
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
                  icon: Icons.science_outlined,
                  title: currentUser.displayName,
                  subtitle: l10n.labExpertDashboardIntro,
                ),
                const SizedBox(height: 12),
                LabExpertFilterBar(
                  query: _query,
                  onQueryChanged: (value) {
                    setState(() {
                      _query = value.trim().toLowerCase();
                    });
                  },
                  filter: _filter,
                  onFilterChanged: (value) {
                    setState(() {
                      _filter = value;
                    });
                  },
                ),
                if (_isSavingDraft) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 16),
                DashboardSectionTitle(title: l10n.labExpertManagedTestsTitle),
                const SizedBox(height: 8),
                testsAsync.when(
                  data: (catalog) {
                    final tests = catalog.tests;
                    debugPrint(
                      'LabExpertDashboardScreen: source=${catalog.source}, loaded=${tests.length}, '
                      'firestoreCount=${catalog.firestoreCount}, localCount=${catalog.localCount}.',
                    );

                    if (tests.isEmpty) {
                      return DashboardEmptyCard(
                        title: l10n.labExpertManagedTestsTitle,
                        icon: Icons.science_outlined,
                        message: l10n.labExpertNoTestsFound,
                        action: OutlinedButton.icon(
                          onPressed: () => _openCreateEditor(currentUser),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.labExpertAddTest),
                        ),
                      );
                    }

                    final filteredTests = tests.where((test) {
                      final passesFilter = switch (_filter) {
                        LabExpertFilter.all => true,
                        LabExpertFilter.active => test.active,
                        LabExpertFilter.inactive => !test.active,
                      };
                      if (!passesFilter) {
                        return false;
                      }

                      if (_query.isEmpty) {
                        return true;
                      }

                      final haystack = [
                        test.name,
                        test.shortName,
                        test.category,
                        test.sampleType,
                        test.unit,
                        ...test.searchKeywords,
                      ].join(' ').toLowerCase();
                      return haystack.contains(_query);
                    }).toList();

                    final activeCount = tests.where((test) => test.active).length;
                    final inactiveCount = tests.length - activeCount;

                    return Column(
                      children: [
                        if (!catalog.hasFirestoreData)
                          DashboardInfoCard(
                            icon: Icons.cloud_off_outlined,
                            message: l10n.labExpertFallbackCatalogNotice,
                            action: OutlinedButton.icon(
                              onPressed: () => _openCreateEditor(currentUser),
                              icon: const Icon(Icons.add),
                              label: Text(l10n.labExpertAddTest),
                            ),
                          ),
                        if (!catalog.hasFirestoreData) const SizedBox(height: 12),
                        LabExpertStatsRow(
                          total: tests.length,
                          active: activeCount,
                          inactive: inactiveCount,
                        ),
                        const SizedBox(height: 12),
                        if (filteredTests.isEmpty)
                          DashboardEmptyCard(
                            title: l10n.labExpertManagedTestsTitle,
                            icon: Icons.search_off,
                            message: l10n.labExpertNoSearchResults,
                          )
                        else
                          ...filteredTests.map(
                            (test) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: LabExpertTestCard(
                                test: test,
                                isBusy: _busyTestIds.contains(test.id),
                                onEdit: () => _openEditEditor(
                                  actor: currentUser,
                                  test: test,
                                ),
                                onToggleActive: () => _toggleActive(
                                  actor: currentUser,
                                  test: test,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                  loading: () => const DashboardLoadingCard(),
                  error: (error, _) => DashboardErrorCard(
                    title: l10n.labExpertManagedTestsTitle,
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
