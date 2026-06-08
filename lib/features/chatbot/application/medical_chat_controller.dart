import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../dashboard/models/chat_message.dart';
import '../../dashboard/models/lab_test.dart';
import '../../medical_tests/domain/entities/medical_test_reference.dart';
import '../data/backend/medical_chat_backend_service.dart';
import 'medical_chat_service.dart';

final medicalChatServiceProvider = Provider<MedicalChatService>((ref) {
  return const MedicalChatService();
});

final medicalChatBackendServiceProvider =
    Provider<MedicalChatBackendService>((ref) {
  return MedicalChatBackendService();
});

final medicalChatControllerProvider =
    StateNotifierProvider.autoDispose<MedicalChatController, MedicalChatState>(
  (ref) => MedicalChatController(),
);

class MedicalChatController extends StateNotifier<MedicalChatState> {
  MedicalChatController() : super(const MedicalChatState());

  void ensureGreeting(AppLocalizations l10n) {
    if (state.messages.isNotEmpty) {
      return;
    }
    state = state.copyWith(
      messages: [
        ChatMessage(
          text: l10n.medicalCoachGreeting,
          isBot: true,
        ),
      ],
    );
  }

  Future<void> sendMessage({
    required String message,
    required AppLocalizations l10n,
    required MedicalChatService service,
    required MedicalChatBackendService backendService,
    required List<LabTest> history,
    required Map<String, MedicalTestReference> referencesById,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final nextMessages = [
      ...state.messages,
      ChatMessage(text: trimmed, isBot: false),
    ];
    state = state.copyWith(
      messages: nextMessages,
      isSending: true,
      usedFallback: false,
      clearError: true,
    );

    String reply;
    try {
      debugPrint('MedicalChatController: request sent to OpenAI chat service.');
      final backendReply = await backendService.createReply(
        userMessage: trimmed,
        l10n: l10n,
        historyMessages: nextMessages,
        historyResults: history,
        referencesById: referencesById,
      );
      if (backendReply != null) {
        debugPrint(
            'MedicalChatController: response received from OpenAI service.');
        reply = backendReply.text;
        state = state.copyWith(
          messages: [
            ...nextMessages,
            ChatMessage(text: reply, isBot: true),
          ],
          isSending: false,
          usedFallback: false,
          clearError: true,
        );
        return;
      } else {
        debugPrint(
          'MedicalChatController: fallback triggered because OpenAI returned no reply.',
        );
        reply = service.buildReply(
          message: trimmed,
          l10n: l10n,
          history: history,
          referencesById: referencesById,
        );
        state = state.copyWith(
          messages: [
            ...nextMessages,
            ChatMessage(text: reply, isBot: true),
          ],
          isSending: false,
          usedFallback: true,
          errorMessage: l10n.chatFallbackActiveNotice,
        );
        return;
      }
    } catch (error) {
      debugPrint(
        'MedicalChatController: fallback triggered after OpenAI exception: $error',
      );
      reply = service.buildReply(
        message: trimmed,
        l10n: l10n,
        history: history,
        referencesById: referencesById,
      );
      state = state.copyWith(
        messages: [
          ...nextMessages,
          ChatMessage(text: reply, isBot: true),
        ],
        isSending: false,
        usedFallback: true,
        errorMessage: l10n.chatFallbackActiveNotice,
      );
      return;
    }
  }
}

class MedicalChatState {
  const MedicalChatState({
    this.messages = const [],
    this.isSending = false,
    this.usedFallback = false,
    this.errorMessage,
  });

  final List<ChatMessage> messages;
  final bool isSending;
  final bool usedFallback;
  final String? errorMessage;

  MedicalChatState copyWith({
    List<ChatMessage>? messages,
    bool? isSending,
    bool? usedFallback,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MedicalChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      usedFallback: usedFallback ?? this.usedFallback,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
