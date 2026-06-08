import '../../../core/localization/app_localizations.dart';
import '../../dashboard/models/lab_test.dart';
import '../../medical_tests/domain/entities/medical_test_reference.dart';
import '../../medical_tests/domain/entities/simple_explanation.dart';

class MedicalChatService {
  const MedicalChatService();

  String buildReply({
    required String message,
    required AppLocalizations l10n,
    required List<LabTest> history,
    required Map<String, MedicalTestReference> referencesById,
  }) {
    final normalized = message.trim().toLowerCase();
    if (normalized.isEmpty) {
      return _withDisclaimer(l10n.coachFallbackResponse, l10n);
    }

    final matchedReference = _findReference(normalized, referencesById);
    final wantsPreparation = _containsAny(
      normalized,
      ['prepare', 'preparation', 'fasting', 'before test', 'restriction', 'صيام', 'تحضير', 'قبل الفحص'],
    );
    final wantsDiet = _containsAny(
      normalized,
      ['food', 'diet', 'eat', 'meal', 'nutrition', 'اكل', 'غذاء', 'طعام'],
    );
    final wantsActivity = _containsAny(
      normalized,
      ['activity', 'exercise', 'walk', 'sport', 'نشاط', 'رياضة', 'تمرين'],
    );
    final wantsResults = _containsAny(
      normalized,
      ['latest', 'result', 'history', 'high', 'low', 'normal', 'آخر', 'نتيجة', 'مرتفع', 'منخفض'],
    );

    if (matchedReference != null && wantsPreparation) {
      return _withDisclaimer(_buildPreparationReply(matchedReference, l10n), l10n);
    }

    if (matchedReference != null && !wantsPreparation) {
      return _withDisclaimer(_buildTestSummaryReply(matchedReference, l10n), l10n);
    }

    if (wantsDiet || wantsActivity || wantsResults) {
      if (history.isEmpty) {
        return _withDisclaimer(l10n.coachNoResultsResponse, l10n);
      }
      final latest = history.first;
      return _withDisclaimer(
        _buildHistoryReply(
          latest: latest,
          l10n: l10n,
          wantsDiet: wantsDiet,
          wantsActivity: wantsActivity,
        ),
        l10n,
      );
    }

    return _withDisclaimer(l10n.coachFallbackResponse, l10n);
  }

  MedicalTestReference? _findReference(
    String normalized,
    Map<String, MedicalTestReference> referencesById,
  ) {
    for (final entry in referencesById.entries) {
      final reference = entry.value;
      final keywords = [
        reference.test.id,
        reference.test.name,
        reference.test.shortName,
        ...reference.test.searchKeywords,
      ].map((item) => item.toLowerCase());
      if (keywords.any(normalized.contains)) {
        return reference;
      }
    }
    return null;
  }

  bool _containsAny(String text, List<String> fragments) {
    return fragments.any(text.contains);
  }

  String _buildPreparationReply(
    MedicalTestReference reference,
    AppLocalizations l10n,
  ) {
    final fastingText = reference.preTestInstruction.fastingRequired
        ? '${reference.preTestInstruction.fastingDurationHours} ${l10n.hours}'
        : l10n.notRequired;
    final instructions = reference.preTestInstruction.instructions.isEmpty
        ? l10n.noSpecialPreparation
        : reference.preTestInstruction.instructions.join(' ');
    final restrictions = [
      ...reference.restriction.foodRestrictions,
      ...reference.restriction.medicationRestrictions,
      ...reference.restriction.otherRestrictions,
    ];

    return '${l10n.coachPreparationPrefix}: ${reference.test.name}. '
        '${l10n.sampleType}: ${reference.test.sampleType}. '
        '${l10n.fastingRequirement}: $fastingText. '
        '$instructions '
        '${restrictions.isNotEmpty ? '${l10n.otherRestrictions}: ${restrictions.join(' ')}' : ''}';
  }

  String _buildTestSummaryReply(
    MedicalTestReference reference,
    AppLocalizations l10n,
  ) {
    final explanation = _bestGeneralExplanation(reference.simpleExplanation);
    return '${l10n.coachGeneralAdvicePrefix}: ${reference.test.name}. '
        '$explanation '
        '${l10n.normalRange}: ${reference.referenceRange.normalText} ${reference.referenceRange.unit}.';
  }

  String _buildHistoryReply({
    required LabTest latest,
    required AppLocalizations l10n,
    required bool wantsDiet,
    required bool wantsActivity,
  }) {
    final advice = <String>[];
    if (wantsDiet && latest.dietAdvice.isNotEmpty) {
      advice.add('${l10n.dietAdvice}: ${latest.dietAdvice.join(' ')}');
    }
    if (wantsActivity && latest.physicalActivityAdvice.isNotEmpty) {
      advice.add(
        '${l10n.physicalActivityAdvice}: ${latest.physicalActivityAdvice.join(' ')}',
      );
    }
    if (advice.isEmpty && latest.generalLifestyleAdvice.isNotEmpty) {
      advice.add(
        '${l10n.generalLifestyleAdvice}: ${latest.generalLifestyleAdvice.join(' ')}',
      );
    }

    return '${l10n.coachLatestResultsPrefix}: ${latest.name} - ${latest.status}'
        '${latest.value != null ? ' (${latest.value} ${latest.unit})' : ''}. '
        '${latest.explanation} '
        '${advice.join(' ')}';
  }

  String _bestGeneralExplanation(SimpleExplanation explanation) {
    if (explanation.generalExplanation.isNotEmpty) {
      return explanation.generalExplanation;
    }
    if (explanation.highExplanation.isNotEmpty) {
      return explanation.highExplanation;
    }
    return explanation.lowExplanation;
  }

  String _withDisclaimer(String text, AppLocalizations l10n) {
    if (text.contains(l10n.medicalCoachDisclaimer)) {
      return text;
    }
    return '${text.trim()} ${l10n.medicalCoachDisclaimer}'.trim();
  }
}
