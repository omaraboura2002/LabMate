import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../core/localization/app_localizations.dart';
import '../../../dashboard/models/chat_message.dart';
import '../../../dashboard/models/lab_test.dart';
import '../../../medical_tests/domain/entities/medical_test_reference.dart';

class MedicalChatBackendService {
  MedicalChatBackendService({
    String apiKey = const String.fromEnvironment(
      'OPENAI_API_KEY',
      defaultValue: '',
    ),
    String model = const String.fromEnvironment(
      'OPENAI_CHAT_MODEL',
      defaultValue: 'gpt-4o-mini',
    ),
    String baseUrl = const String.fromEnvironment(
      'OPENAI_BASE_URL',
      defaultValue: 'https://api.openai.com/v1',
    ),
    http.Client? client,
  })  : _apiKey = apiKey,
        _model = model,
        _baseUrl = baseUrl,
        _client = client ?? http.Client();

  final String _apiKey;
  final String _model;
  final String _baseUrl;
  final http.Client _client;

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  Future<BackendChatReply?> createReply({
    required String userMessage,
    required AppLocalizations l10n,
    required List<ChatMessage> historyMessages,
    required List<LabTest> historyResults,
    required Map<String, MedicalTestReference> referencesById,
  }) async {
    if (!isConfigured) {
      debugPrint(
        'MedicalChatBackendService: OPENAI_API_KEY is missing, local fallback will be used.',
      );
      return null;
    }

    final uri = Uri.parse('${_normalizedBaseUrl(_baseUrl)}/responses');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };

    final requestBody = {
      'model': _model,
      'max_output_tokens': 320,
      'input': [
        {
          'role': 'developer',
          'content': _buildInstructions(l10n),
        },
        {
          'role': 'developer',
          'content': _buildContextPrompt(
            l10n: l10n,
            historyResults: historyResults,
            referencesById: referencesById,
          ),
        },
        ..._recentConversation(historyMessages).map(
          (message) => {
            'role': message.isBot ? 'assistant' : 'user',
            'content': message.text,
          },
        ),
      ],
    };

    debugPrint(
      'MedicalChatBackendService: OpenAI request sent to ${uri.toString()} '
      '(model=$_model, messages=${historyMessages.length}, results=${historyResults.length}, references=${referencesById.length}).',
    );

    http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: headers,
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      debugPrint(
        'MedicalChatBackendService: OpenAI request timed out, local fallback will be used.',
      );
      return null;
    } catch (error) {
      debugPrint(
        'MedicalChatBackendService: OpenAI request failed with $error, local fallback will be used.',
      );
      return null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      debugPrint(
        'MedicalChatBackendService: OpenAI responded with ${response.statusCode}, local fallback will be used.',
      );
      return null;
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      debugPrint(
        'MedicalChatBackendService: OpenAI response was not valid JSON, local fallback will be used.',
      );
      return null;
    }

    final reply = _extractReplyText(decoded);
    if (reply == null || reply.trim().isEmpty) {
      debugPrint(
        'MedicalChatBackendService: OpenAI response did not contain text output, local fallback will be used.',
      );
      return null;
    }

    debugPrint(
      'MedicalChatBackendService: response received successfully from OpenAI.',
    );

    return BackendChatReply(
      text: _withDisclaimer(reply.trim(), l10n),
    );
  }

  String _normalizedBaseUrl(String value) {
    var normalized = value.trim();
    if (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  String _buildInstructions(AppLocalizations l10n) {
    final language = l10n.isArabic ? 'Arabic' : 'English';
    return 'You are LabMate Coach inside a Flutter healthcare demo app. '
        'Reply in $language. Give short, clear, educational answers only. '
        'Do not diagnose diseases, do not claim certainty, and do not prescribe treatment. '
        'Use the provided lab references and recent saved results when helpful. '
        'If the user reports severe or urgent symptoms, advise immediate medical care. '
        'Always include this disclaimer exactly once at the end of the answer: '
        '"${l10n.medicalCoachDisclaimer}"';
  }

  String _buildContextPrompt({
    required AppLocalizations l10n,
    required List<LabTest> historyResults,
    required Map<String, MedicalTestReference> referencesById,
  }) {
    final resultsText = historyResults.take(5).map((result) {
      final valueText =
          result.value != null ? ' (${result.value} ${result.unit})' : '';
      return '- ${result.name}: ${result.status}$valueText on ${result.date}. '
          'Explanation: ${result.explanation}';
    }).join('\n');

    final referenceText = referencesById.values.take(8).map((reference) {
      final restrictions = [
        ...reference.restriction.foodRestrictions,
        ...reference.restriction.medicationRestrictions,
        ...reference.restriction.otherRestrictions,
      ];
      final fastingText = reference.preTestInstruction.fastingRequired
          ? '${reference.preTestInstruction.fastingDurationHours} ${l10n.hours}'
          : l10n.notRequired;
      return '- ${reference.test.name} (${reference.test.shortName}): '
          'sample=${reference.test.sampleType}, '
          'fasting=$fastingText, '
          'range=${reference.referenceRange.normalText} ${reference.referenceRange.unit}, '
          'instructions=${reference.preTestInstruction.instructions.join('; ')}, '
          'restrictions=${restrictions.join('; ')}';
    }).join('\n');

    return 'Patient context for this reply.\n'
        'Recent saved lab results:\n'
        '${resultsText.isEmpty ? '- None available.' : resultsText}\n\n'
        'Reference dataset summary:\n'
        '${referenceText.isEmpty ? '- No reference entries available.' : referenceText}';
  }

  String? _extractReplyText(Map<String, dynamic> decoded) {
    final outputText = decoded['output_text'];
    if (outputText is String && outputText.trim().isNotEmpty) {
      return outputText.trim();
    }

    final output = decoded['output'];
    if (output is! List) {
      return null;
    }

    final parts = <String>[];
    for (final item in output) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final content = item['content'];
      if (content is! List) {
        continue;
      }

      for (final chunk in content) {
        if (chunk is! Map<String, dynamic>) {
          continue;
        }
        final text = _extractContentText(chunk);
        if (text != null && text.isNotEmpty) {
          parts.add(text);
        }
      }
    }

    if (parts.isEmpty) {
      return null;
    }
    return parts.join('\n').trim();
  }

  String? _extractContentText(Map<String, dynamic> chunk) {
    final directText = chunk['text'];
    if (directText is String && directText.trim().isNotEmpty) {
      return directText.trim();
    }

    if (directText is Map<String, dynamic>) {
      final nestedValue = directText['value'] ?? directText['text'];
      if (nestedValue is String && nestedValue.trim().isNotEmpty) {
        return nestedValue.trim();
      }
    }

    final nestedText = chunk['content'];
    if (nestedText is String && nestedText.trim().isNotEmpty) {
      return nestedText.trim();
    }

    return null;
  }

  String _withDisclaimer(String text, AppLocalizations l10n) {
    if (text.contains(l10n.medicalCoachDisclaimer)) {
      return text;
    }
    return '${text.trim()} ${l10n.medicalCoachDisclaimer}'.trim();
  }

  Iterable<ChatMessage> _recentConversation(List<ChatMessage> historyMessages) {
    if (historyMessages.length <= 8) {
      return historyMessages;
    }
    return historyMessages.skip(historyMessages.length - 8);
  }
}

class BackendChatReply {
  const BackendChatReply({
    required this.text,
  });

  final String text;
}
