import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/entities/app_user.dart';
import '../application/lab_result_interpreter.dart';
import '../application/medical_reference_providers.dart';
import '../data/repositories/patient_lab_results_repository.dart';
import '../domain/entities/interpreted_test_result.dart';
import '../domain/entities/medical_test_definition.dart';
import '../domain/entities/medical_test_reference.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/responsive/responsive_grid.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../../shared/presentation/widgets/status_badge.dart';

class MedicalTestsHomePage extends ConsumerStatefulWidget {
  const MedicalTestsHomePage({
    super.key,
    required this.isGuest,
  });

  final bool isGuest;

  @override
  ConsumerState<MedicalTestsHomePage> createState() =>
      _MedicalTestsHomePageState();
}

class _MedicalTestsHomePageState extends ConsumerState<MedicalTestsHomePage> {
  final _searchController = TextEditingController();
  final _valueController = TextEditingController();
  String _query = '';
  String? _selectedTestId;
  InterpretedTestResult? _interpretedResult;
  bool _isSavingResult = false;

  @override
  void dispose() {
    _searchController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  void _applyFilter(String value) {
    setState(() {
      _query = value.trim().toLowerCase();
    });
  }

  Future<void> _interpret(MedicalTestReference reference) async {
    final l10n = context.l10n;
    final value = double.tryParse(_valueController.text.trim());
    if (value == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.enterNumericValue)),
      );
      return;
    }

    final result = ref.read(labResultInterpreterProvider).interpret(
          reference: reference,
          enteredValue: value,
        );

    setState(() {
      _interpretedResult = result;
    });
  }

  Future<void> _saveResult(MedicalTestReference reference) async {
    final l10n = context.l10n;
    final user = ref.read(authControllerProvider).user;
    final result = _interpretedResult;

    if (result == null || user == null || !_canSaveForUser(user)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.signInToSaveResults)),
      );
      return;
    }

    setState(() {
      _isSavingResult = true;
    });

    try {
      await ref.read(patientLabResultsRepositoryProvider).saveResult(
            user: user,
            reference: reference,
            interpretedResult: result,
          );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.resultSavedSuccessfully)),
      );
    } on PatientLabResultSaveException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().isEmpty
                ? l10n.couldNotSaveResult
                : error.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingResult = false;
        });
      }
    }
  }

  bool _canSaveForUser(AppUser user) {
    return !user.isGuest && user.role == UserRole.patient;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final testsAsync = ref.watch(medicalTestsProvider);
    final currentUser = ref.watch(authControllerProvider).user;
    final selectedReferenceAsync = _selectedTestId == null
        ? null
        : ref.watch(medicalTestReferenceProvider(_selectedTestId!));

    return ResponsiveContentWrapper(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: AppBreakpoints.pagePaddingFor(context),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.biotech_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.preTestGuidance,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.medicalReferenceIntro),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: _applyFilter,
                    decoration: InputDecoration(
                      hintText: l10n.searchMedicalTests,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          testsAsync.when(
            data: (tests) {
              final filteredTests = tests.where((test) {
                if (_query.isEmpty) {
                  return true;
                }
                final haystack = [
                  test.name,
                  test.shortName,
                  test.category,
                  ...test.searchKeywords,
                ].join(' ').toLowerCase();
                return haystack.contains(_query);
              }).toList();

              if (filteredTests.isEmpty) {
                return DashboardEmptyCard(
                  message: l10n.noMatchingTests,
                  icon: Icons.search_off,
                );
              }

              return Column(
                children: [
                  _TestPickerCard(
                    tests: filteredTests,
                    selectedTestId: _selectedTestId,
                    onChanged: (value) {
                      setState(() {
                        _selectedTestId = value;
                        _interpretedResult = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (selectedReferenceAsync != null)
                    selectedReferenceAsync.when(
                      data: (reference) {
                        if (reference == null) {
                          return DashboardInfoCard(
                            icon: Icons.warning_amber_outlined,
                            message: l10n.referenceDataUnavailable,
                          );
                        }

                        return _ReferenceInterpreterCard(
                          reference: reference,
                          valueController: _valueController,
                          onInterpret: () => _interpret(reference),
                          onSave: () => _saveResult(reference),
                          result: _interpretedResult,
                          canSave:
                              currentUser != null && _canSaveForUser(currentUser),
                          isSaving: _isSavingResult,
                        );
                      },
                      loading: () => const DashboardLoadingCard(),
                      error: (error, _) => DashboardErrorCard(
                        title: l10n.referenceDataUnavailable,
                        message: error.toString(),
                      ),
                    ),
                ],
              );
            },
            loading: () => const DashboardLoadingCard(),
            error: (error, _) => DashboardErrorCard(
              title: l10n.referenceDataUnavailable,
              message: error.toString(),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.isGuest)
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(l10n.limitedAccess),
                subtitle: Text(l10n.signInToUnlock),
              ),
            ),
        ],
      ),
    );
  }
}

class _TestPickerCard extends StatelessWidget {
  const _TestPickerCard({
    required this.tests,
    required this.selectedTestId,
    required this.onChanged,
  });

  final List<MedicalTestDefinition> tests;
  final String? selectedTestId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DropdownButtonFormField<String>(
          value: selectedTestId,
          decoration: InputDecoration(labelText: l10n.selectMedicalTest),
          items: tests
              .map(
                (test) => DropdownMenuItem<String>(
                  value: test.id,
                  child: Text(
                    '${test.name} (${test.shortName})',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _ReferenceInterpreterCard extends StatelessWidget {
  const _ReferenceInterpreterCard({
    required this.reference,
    required this.valueController,
    required this.onInterpret,
    required this.onSave,
    required this.result,
    required this.canSave,
    required this.isSaving,
  });

  final MedicalTestReference reference;
  final TextEditingController valueController;
  final VoidCallback onInterpret;
  final VoidCallback onSave;
  final InterpretedTestResult? result;
  final bool canSave;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final supportsSingleNumericValue = reference.referenceRange.low != null ||
        reference.referenceRange.high != null;
    final hasAnyRestrictions =
        reference.restriction.foodRestrictions.isNotEmpty ||
            reference.restriction.medicationRestrictions.isNotEmpty ||
            reference.restriction.otherRestrictions.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reference.test.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.beforeTestSummary,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ResponsiveGrid(
              minItemWidth: 180,
              maxColumns: 4,
              spacing: 10,
              mainAxisExtent: 104,
              children: [
                _SummaryChipCard(
                  icon: Icons.category_outlined,
                  label: l10n.testCategory,
                  value: reference.test.category,
                ),
                _SummaryChipCard(
                  icon: Icons.science_outlined,
                  label: l10n.sampleType,
                  value: reference.test.sampleType,
                ),
                _SummaryChipCard(
                  icon: Icons.no_meals_outlined,
                  label: l10n.fastingRequirement,
                  value: reference.preTestInstruction.fastingRequired
                      ? '${reference.preTestInstruction.fastingDurationHours} ${l10n.hours}'
                      : l10n.notRequired,
                ),
                _SummaryChipCard(
                  icon: Icons.straighten_outlined,
                  label: l10n.normalRange,
                  value:
                      '${reference.referenceRange.normalText} ${reference.referenceRange.unit}'
                          .trim(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _GuidanceSection(
              title: l10n.preparationChecklist,
              icon: Icons.fact_check_outlined,
              items: reference.preTestInstruction.instructions,
            ),
            if (!reference.preTestInstruction.fastingRequired &&
                reference.preTestInstruction.instructions.isEmpty)
              _EmptyGuidanceNote(message: l10n.noSpecialPreparation),
            if (reference.restriction.foodRestrictions.isNotEmpty) ...[
              const SizedBox(height: 8),
              _GuidanceSection(
                title: l10n.foodRestrictions,
                icon: Icons.restaurant_outlined,
                items: reference.restriction.foodRestrictions,
              ),
            ],
            if (reference.restriction.medicationRestrictions.isNotEmpty) ...[
              const SizedBox(height: 8),
              _GuidanceSection(
                title: l10n.medicationRestrictions,
                icon: Icons.medication_outlined,
                items: reference.restriction.medicationRestrictions,
              ),
            ],
            if (reference.restriction.otherRestrictions.isNotEmpty) ...[
              const SizedBox(height: 8),
              _GuidanceSection(
                title: l10n.otherRestrictions,
                icon: Icons.warning_amber_outlined,
                items: reference.restriction.otherRestrictions,
              ),
            ],
            if (!hasAnyRestrictions) ...[
              const SizedBox(height: 8),
              _EmptyGuidanceNote(message: l10n.noSpecialPreparation),
            ],
            const SizedBox(height: 16),
            if (supportsSingleNumericValue) ...[
              TextField(
                controller: valueController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText:
                      '${l10n.enterResultValue} (${reference.test.unit})',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onInterpret,
                icon: const Icon(Icons.analytics_outlined),
                label: Text(l10n.interpretResult),
              ),
            ] else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(l10n.panelTestNotice),
              ),
            if (result != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonalIcon(
                  onPressed: supportsSingleNumericValue && canSave && !isSaving
                      ? onSave
                      : null,
                  icon: isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    isSaving ? l10n.savingResult : l10n.saveInterpretedResult,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _InterpretationResultView(result: result!),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryChipCard extends StatelessWidget {
  const _SummaryChipCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 220),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidanceSection extends StatelessWidget {
  const _GuidanceSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Icon(Icons.circle, size: 6),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyGuidanceNote extends StatelessWidget {
  const _EmptyGuidanceNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message),
    );
  }
}

class _InterpretationResultView extends StatelessWidget {
  const _InterpretationResultView({required this.result});

  final InterpretedTestResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (result.classification) {
      TestResultClassification.low => (l10n.lowResult, Colors.orange),
      TestResultClassification.normal => (l10n.normalResult, Colors.green),
      TestResultClassification.high => (l10n.highResult, Colors.redAccent),
      TestResultClassification.unavailable => (
          l10n.unavailableResult,
          Colors.blueGrey
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(
              label: label,
              color: color,
            ),
            if (result.isCritical)
              StatusBadge(
                label: l10n.criticalAlert,
                color: Colors.red,
              ),
          ],
        ),
        if (result.alertMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            result.alertMessage!,
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(result.explanation),
        const SizedBox(height: 12),
        if (result.dietAdvice.isNotEmpty) ...[
          Text(
            l10n.dietAdvice,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...result.dietAdvice.map((item) => Text('• $item')),
          const SizedBox(height: 8),
        ],
        if (result.physicalActivityAdvice.isNotEmpty) ...[
          Text(
            l10n.physicalActivityAdvice,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...result.physicalActivityAdvice.map((item) => Text('• $item')),
          const SizedBox(height: 8),
        ],
        if (result.generalLifestyleAdvice.isNotEmpty) ...[
          Text(
            l10n.generalLifestyleAdvice,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...result.generalLifestyleAdvice.map((item) => Text('• $item')),
        ] else
          Text(l10n.noLifestyleRecommendations),
        const SizedBox(height: 12),
        Text(
          result.disclaimer,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
