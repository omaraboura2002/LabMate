import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../dashboard/data/lab_history_repository.dart';
import '../../dashboard/models/chat_message.dart';
import '../../medical_tests/application/medical_reference_providers.dart';
import '../../medical_tests/domain/entities/medical_test_reference.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';
import '../../shared/presentation/responsive/responsive_content_wrapper.dart';
import '../../shared/presentation/widgets/dashboard_state_cards.dart';
import '../application/medical_chat_controller.dart';

class MedicalChatPage extends ConsumerStatefulWidget {
  const MedicalChatPage({super.key});

  @override
  ConsumerState<MedicalChatPage> createState() => _MedicalChatPageState();
}

class _MedicalChatPageState extends ConsumerState<MedicalChatPage> {
  final _messageController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref
          .read(medicalChatControllerProvider.notifier)
          .ensureGreeting(context.l10n);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chatState = ref.watch(medicalChatControllerProvider);
    final controller = ref.read(medicalChatControllerProvider.notifier);
    final service = ref.read(medicalChatServiceProvider);
    final backendService = ref.read(medicalChatBackendServiceProvider);
    final historyAsync = ref.watch(labHistoryProvider);
    final referencesAsync = ref.watch(medicalTestReferencesProvider);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ResponsiveContentWrapper(
      padding: EdgeInsets.zero,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: referencesAsync.when(
                data: (references) {
                  return historyAsync.when(
                    data: (history) {
                      final topSections = <Widget>[
                        _CoachHeaderCard(
                          title: l10n.medicalCoachTitle,
                          disclaimer: l10n.medicalCoachDisclaimer,
                        ),
                        if (!backendService.isConfigured)
                          DashboardInfoCard(
                            icon: Icons.cloud_off_outlined,
                            title: l10n.coach,
                            message: l10n.openAiFallbackNotice,
                          ),
                        if (chatState.errorMessage != null)
                          DashboardInfoCard(
                            icon: Icons.info_outline,
                            title: l10n.coach,
                            message: chatState.errorMessage!,
                          ),
                      ];

                      return Column(
                        children: [
                          Expanded(
                            child: _MessagesList(
                              topSections: topSections,
                              messages: chatState.messages,
                              showEmptyState: chatState.messages.length <= 1,
                            ),
                          ),
                          AnimatedPadding(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeOut,
                            padding: EdgeInsets.only(
                              bottom: keyboardInset > 0
                                  ? 8
                                  : math.max(
                                      8,
                                      MediaQuery.paddingOf(context).bottom,
                                    ),
                            ),
                            child: _Composer(
                              controller: _messageController,
                              hintText: l10n.askAboutTestsHint,
                              sendLabel: l10n.send,
                              isSending: chatState.isSending,
                              onSend: () async {
                                if (chatState.isSending) {
                                  return;
                                }

                                final message = _messageController.text;
                                if (message.trim().isEmpty) {
                                  return;
                                }

                                _messageController.clear();

                                await controller.sendMessage(
                                  message: message,
                                  l10n: l10n,
                                  service: service,
                                  backendService: backendService,
                                  history: history,
                                  referencesById: references,
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                    loading: () => const Center(child: DashboardLoadingCard()),
                    error: (error, _) => Center(
                      child: DashboardErrorCard(
                        title: l10n.historyLoadError,
                        message: error.toString(),
                      ),
                    ),
                  );
                },
                loading: () => const Center(child: DashboardLoadingCard()),
                error: (error, _) => Center(
                  child: DashboardErrorCard(
                    title: l10n.referenceDataUnavailable,
                    message: error.toString(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoachHeaderCard extends StatelessWidget {
  const _CoachHeaderCard({
    required this.title,
    required this.disclaimer,
  });

  final String title;
  final String disclaimer;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.55),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            Icons.smart_toy_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        subtitle: Text(disclaimer),
      ),
    );
  }
}

class _MessagesList extends StatelessWidget {
  const _MessagesList({
    required this.topSections,
    required this.messages,
    required this.showEmptyState,
  });

  final List<Widget> topSections;
  final List<ChatMessage> messages;
  final bool showEmptyState;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sectionCount = topSections.length;
    final extraEmptyCard = showEmptyState ? 1 : 0;

    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: AppBreakpoints.pagePaddingFor(
        context,
        top: 16,
        bottom: 28,
      ),
      itemCount: sectionCount + extraEmptyCard + messages.length,
      itemBuilder: (context, index) {
        if (index < sectionCount) {
          return Padding(
            padding: EdgeInsets.only(bottom: index == sectionCount - 1 ? 16 : 8),
            child: topSections[index],
          );
        }

        final adjustedIndex = index - sectionCount;
        if (showEmptyState && adjustedIndex == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DashboardEmptyCard(
              title: l10n.coach,
              icon: Icons.forum_outlined,
              message: l10n.coachEmptyState,
            ),
          );
        }

        final messageIndex = showEmptyState ? adjustedIndex - 1 : adjustedIndex;
        final message = messages[messageIndex];
        return _ChatBubble(message: message);
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    final alignment = isBot
        ? AlignmentDirectional.centerStart
        : AlignmentDirectional.centerEnd;
    final color = isBot
        ? Theme.of(context).colorScheme.secondaryContainer
        : Theme.of(context).colorScheme.primaryContainer;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxBubbleWidth = screenWidth < 600 ? screenWidth * 0.82 : 520.0;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message.text,
          softWrap: true,
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hintText,
    required this.sendLabel,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final String hintText;
  final String sendLabel;
  final bool isSending;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return SafeArea(
      top: false,
      bottom: !keyboardVisible,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 420;

                if (compact) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ComposerTextField(
                        controller: controller,
                        hintText: hintText,
                        onSend: onSend,
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: isSending ? null : onSend,
                        icon: isSending
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send),
                        label: Text(sendLabel),
                      ),
                    ],
                  );
                }

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: _ComposerTextField(
                        controller: controller,
                        hintText: hintText,
                        onSend: onSend,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: isSending ? null : onSend,
                      child: isSending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(sendLabel),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ComposerTextField extends StatelessWidget {
  const _ComposerTextField({
    required this.controller,
    required this.hintText,
    required this.onSend,
  });

  final TextEditingController controller;
  final String hintText;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.send,
      decoration: InputDecoration(
        hintText: hintText,
        border: InputBorder.none,
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 10,
        ),
      ),
      onSubmitted: (_) => onSend(),
    );
  }
}
