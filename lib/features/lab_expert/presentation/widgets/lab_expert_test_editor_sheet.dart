import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../data/models/lab_expert_test_draft.dart';

Future<LabExpertTestDraft?> showLabExpertTestEditorSheet({
  required BuildContext context,
  required LabExpertTestDraft draft,
}) {
  return showModalBottomSheet<LabExpertTestDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ResponsiveContentWrapper(
      maxWidth: 860,
      padding: EdgeInsets.zero,
      child: _LabExpertTestEditorSheet(draft: draft),
    ),
  );
}

class _LabExpertTestEditorSheet extends StatefulWidget {
  const _LabExpertTestEditorSheet({required this.draft});

  final LabExpertTestDraft draft;

  @override
  State<_LabExpertTestEditorSheet> createState() =>
      _LabExpertTestEditorSheetState();
}

class _LabExpertTestEditorSheetState extends State<_LabExpertTestEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _sampleTypeController;
  late final TextEditingController _unitController;
  late final TextEditingController _fastingHoursController;
  late final TextEditingController _preparationController;
  late final TextEditingController _foodRestrictionsController;
  late final TextEditingController _medicationRestrictionsController;
  late final TextEditingController _otherRestrictionsController;
  late final TextEditingController _normalMinController;
  late final TextEditingController _normalMaxController;
  late final TextEditingController _criticalLowController;
  late final TextEditingController _criticalHighController;
  late final TextEditingController _lowExplanationController;
  late final TextEditingController _highExplanationController;
  late final TextEditingController _dietAdviceController;
  late final TextEditingController _activityAdviceController;
  late final TextEditingController _lifestyleAdviceController;

  late bool _fastingRequired;
  late bool _isPanelTest;

  @override
  void initState() {
    super.initState();
    final draft = widget.draft;
    _nameController = TextEditingController(text: draft.name);
    _categoryController = TextEditingController(text: draft.category);
    _sampleTypeController = TextEditingController(text: draft.sampleType);
    _unitController = TextEditingController(text: draft.unit);
    _fastingHoursController =
        TextEditingController(text: draft.fastingHours.toString());
    _preparationController = TextEditingController(
      text: draft.preparationInstructions.join('\n'),
    );
    _foodRestrictionsController = TextEditingController(
      text: draft.foodRestrictions.join('\n'),
    );
    _medicationRestrictionsController = TextEditingController(
      text: draft.medicationRestrictions.join('\n'),
    );
    _otherRestrictionsController = TextEditingController(
      text: draft.otherRestrictions.join('\n'),
    );
    _normalMinController = TextEditingController(
      text: draft.normalMin?.toString() ?? '',
    );
    _normalMaxController = TextEditingController(
      text: draft.normalMax?.toString() ?? '',
    );
    _criticalLowController = TextEditingController(
      text: draft.criticalLow?.toString() ?? '',
    );
    _criticalHighController = TextEditingController(
      text: draft.criticalHigh?.toString() ?? '',
    );
    _lowExplanationController =
        TextEditingController(text: draft.lowExplanation);
    _highExplanationController =
        TextEditingController(text: draft.highExplanation);
    _dietAdviceController = TextEditingController(
      text: draft.dietAdvice.join('\n'),
    );
    _activityAdviceController = TextEditingController(
      text: draft.physicalActivityAdvice.join('\n'),
    );
    _lifestyleAdviceController = TextEditingController(
      text: draft.generalLifestyleAdvice.join('\n'),
    );

    _fastingRequired = draft.fastingRequired;
    _isPanelTest = draft.isPanelTest;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _sampleTypeController.dispose();
    _unitController.dispose();
    _fastingHoursController.dispose();
    _preparationController.dispose();
    _foodRestrictionsController.dispose();
    _medicationRestrictionsController.dispose();
    _otherRestrictionsController.dispose();
    _normalMinController.dispose();
    _normalMaxController.dispose();
    _criticalLowController.dispose();
    _criticalHighController.dispose();
    _lowExplanationController.dispose();
    _highExplanationController.dispose();
    _dietAdviceController.dispose();
    _activityAdviceController.dispose();
    _lifestyleAdviceController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final fastingHours = int.tryParse(_fastingHoursController.text.trim()) ?? 0;
    final normalMin = _parseDouble(_normalMinController.text);
    final normalMax = _parseDouble(_normalMaxController.text);
    final criticalLow = _parseDouble(_criticalLowController.text);
    final criticalHigh = _parseDouble(_criticalHighController.text);

    if (!_isPanelTest) {
      if (normalMin == null || normalMax == null) {
        _showInlineError(l10n.labExpertEnterValidNumber);
        return;
      }
      if (normalMin >= normalMax) {
        _showInlineError(l10n.labExpertNormalRangeValidation);
        return;
      }
      if (criticalLow == null || criticalLow >= normalMin) {
        _showInlineError(l10n.labExpertCriticalLowValidation);
        return;
      }
      if (criticalHigh == null || criticalHigh <= normalMax) {
        _showInlineError(l10n.labExpertCriticalHighValidation);
        return;
      }
    }

    Navigator.of(context).pop(
      LabExpertTestDraft(
        id: widget.draft.id,
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        sampleType: _sampleTypeController.text.trim(),
        unit: _unitController.text.trim(),
        fastingRequired: _fastingRequired,
        fastingHours: fastingHours,
        preparationInstructions: _parseLines(_preparationController.text),
        foodRestrictions: _parseLines(_foodRestrictionsController.text),
        medicationRestrictions:
            _parseLines(_medicationRestrictionsController.text),
        otherRestrictions: _parseLines(_otherRestrictionsController.text),
        normalMin: _isPanelTest ? null : normalMin,
        normalMax: _isPanelTest ? null : normalMax,
        criticalLow: _isPanelTest ? null : criticalLow,
        criticalHigh: _isPanelTest ? null : criticalHigh,
        lowExplanation: _lowExplanationController.text.trim(),
        highExplanation: _highExplanationController.text.trim(),
        dietAdvice: _parseLines(_dietAdviceController.text),
        physicalActivityAdvice: _parseLines(_activityAdviceController.text),
        generalLifestyleAdvice: _parseLines(_lifestyleAdviceController.text),
        active: widget.draft.active,
        isPanelTest: _isPanelTest,
      ),
    );
  }

  void _showInlineError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  double? _parseDouble(String raw) {
    return double.tryParse(raw.trim());
  }

  List<String> _parseLines(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return context.l10n.labExpertRequiredField;
    }
    return null;
  }

  String? _numberValidator(String? value) {
    if (_isPanelTest) {
      return null;
    }
    if (value == null || value.trim().isEmpty) {
      return context.l10n.labExpertRequiredField;
    }
    if (double.tryParse(value.trim()) == null) {
      return context.l10n.labExpertEnterValidNumber;
    }
    return null;
  }

  String? _fastingHoursValidator(String? value) {
    if (!_fastingRequired) {
      return null;
    }
    if (value == null || value.trim().isEmpty) {
      return context.l10n.labExpertRequiredField;
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return context.l10n.labExpertEnterValidNumber;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.92,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.draft.id == null
                          ? l10n.labExpertAddTest
                          : l10n.labExpertEditTest,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextFormField(
                      controller: _nameController,
                      validator: _requiredValidator,
                      decoration:
                          InputDecoration(labelText: l10n.labExpertTestName),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _categoryController,
                      validator: _requiredValidator,
                      decoration: InputDecoration(labelText: l10n.testCategory),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _sampleTypeController,
                      validator: _requiredValidator,
                      decoration: InputDecoration(labelText: l10n.sampleType),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _unitController,
                      validator: _requiredValidator,
                      decoration: InputDecoration(labelText: l10n.unit),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _fastingRequired,
                      title: Text(l10n.fastingRequiredLabel),
                      onChanged: (value) {
                        setState(() {
                          _fastingRequired = value;
                          if (!value) {
                            _fastingHoursController.text = '0';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _fastingHoursController,
                      validator: _fastingHoursValidator,
                      keyboardType: TextInputType.number,
                      decoration:
                          InputDecoration(labelText: l10n.labExpertFastingHours),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isPanelTest,
                      title: Text(l10n.labExpertPanelTestToggle),
                      subtitle: Text(l10n.labExpertPanelTestSubtitle),
                      onChanged: (value) {
                        setState(() {
                          _isPanelTest = value;
                          if (value) {
                            _unitController.text = 'panel';
                            _normalMinController.clear();
                            _normalMaxController.clear();
                            _criticalLowController.clear();
                            _criticalHighController.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _preparationController,
                      label: l10n.labExpertPreparationInstructions,
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _foodRestrictionsController,
                      label: l10n.foodRestrictions,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _medicationRestrictionsController,
                      label: l10n.medicationRestrictions,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _otherRestrictionsController,
                      label: l10n.otherRestrictions,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.labExpertReferenceRangeSection,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _normalMinController,
                      validator: _numberValidator,
                      enabled: !_isPanelTest,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: l10n.labExpertNormalMin),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _normalMaxController,
                      validator: _numberValidator,
                      enabled: !_isPanelTest,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: l10n.labExpertNormalMax),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _criticalLowController,
                      validator: _numberValidator,
                      enabled: !_isPanelTest,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: l10n.labExpertCriticalLow),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _criticalHighController,
                      validator: _numberValidator,
                      enabled: !_isPanelTest,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: l10n.labExpertCriticalHigh),
                    ),
                    const SizedBox(height: 16),
                    _MultilineField(
                      controller: _lowExplanationController,
                      label: l10n.labExpertLowExplanation,
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _highExplanationController,
                      label: l10n.labExpertHighExplanation,
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _dietAdviceController,
                      label: l10n.dietAdvice,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _activityAdviceController,
                      label: l10n.physicalActivityAdvice,
                    ),
                    const SizedBox(height: 12),
                    _MultilineField(
                      controller: _lifestyleAdviceController,
                      label: l10n.generalLifestyleAdvice,
                      validator: _requiredValidator,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 360;
                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.cancel),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _submit,
                          child: Text(l10n.save),
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _submit,
                          child: Text(l10n.save),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MultilineField extends StatelessWidget {
  const _MultilineField({
    required this.controller,
    required this.label,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      minLines: 3,
      maxLines: 5,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        hintText: context.l10n.labExpertOneItemPerLineHint,
      ),
    );
  }
}
