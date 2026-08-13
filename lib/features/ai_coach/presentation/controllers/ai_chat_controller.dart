import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:fittrack/features/ai_coach/presentation/providers/ai_coach_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AiChatRole { user, coach }

class AiChatMessage {
  const AiChatMessage({
    required this.role,
    required this.text,
    required this.sentAt,
    this.suggestions = const [],
  });

  final AiChatRole role;
  final String text;
  final DateTime sentAt;
  final List<String> suggestions;
}

class AiChatState {
  const AiChatState({
    this.messages = const [],
    this.isSending = false,
    this.error,
    this.failedMessage,
  });

  final List<AiChatMessage> messages;
  final bool isSending;
  final AppException? error;
  final String? failedMessage;

  AiChatState copyWith({
    List<AiChatMessage>? messages,
    bool? isSending,
    AppException? error,
    bool clearError = false,
    String? failedMessage,
    bool clearFailedMessage = false,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      error: clearError ? null : error ?? this.error,
      failedMessage: clearFailedMessage
          ? null
          : failedMessage ?? this.failedMessage,
    );
  }
}

class AiChatController extends Notifier<AiChatState> {
  @override
  AiChatState build() => const AiChatState();

  Future<void> send(String rawMessage) async {
    final message = rawMessage.trim();
    if (message.isEmpty || state.isSending) return;
    final history = _history(state.messages);
    state = state.copyWith(
      messages: [
        ...state.messages,
        AiChatMessage(
          role: AiChatRole.user,
          text: message,
          sentAt: DateTime.now(),
        ),
      ],
      isSending: true,
      clearError: true,
      clearFailedMessage: true,
    );
    await _request(message, history);
  }

  Future<void> retry() async {
    final failedMessage = state.failedMessage;
    if (failedMessage == null || state.isSending) return;
    final historyMessages = state.messages.isNotEmpty
        ? state.messages.sublist(0, state.messages.length - 1)
        : const <AiChatMessage>[];
    state = state.copyWith(
      isSending: true,
      clearError: true,
      clearFailedMessage: true,
    );
    await _request(failedMessage, _history(historyMessages));
  }

  Future<void> _request(
    String message,
    List<AiCoachConversationTurn> history,
  ) async {
    final result = await ref
        .read(aiCoachRepositoryProvider)
        .answer(AiCoachQuestion(message: message, history: history));
    state = switch (result) {
      Success<AiCoachReply>(:final data) => state.copyWith(
        messages: [
          ...state.messages,
          AiChatMessage(
            role: AiChatRole.coach,
            text: data.message,
            suggestions: data.suggestions,
            sentAt: DateTime.now(),
          ),
        ],
        isSending: false,
        clearError: true,
        clearFailedMessage: true,
      ),
      Failure<AiCoachReply>(:final error) => state.copyWith(
        isSending: false,
        error: error,
        failedMessage: message,
      ),
    };
  }

  List<AiCoachConversationTurn> _history(List<AiChatMessage> messages) {
    return messages
        .map(
          (message) => AiCoachConversationTurn(
            role: message.role == AiChatRole.user ? 'user' : 'assistant',
            message: message.text,
          ),
        )
        .toList(growable: false);
  }
}

final aiChatControllerProvider =
    NotifierProvider.autoDispose<AiChatController, AiChatState>(
      AiChatController.new,
    );
