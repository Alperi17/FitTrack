import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';

class AiCoachPrompt {
  const AiCoachPrompt({
    required this.question,
    required this.context,
    this.history = const [],
  });

  final String question;
  final AiCoachContext context;
  final List<AiCoachConversationTurn> history;

  Map<String, Object?> toJson() => {
    'question': question,
    'context': context.toJson(),
    if (history.isNotEmpty)
      'history': history.map((turn) => turn.toJson()).toList(growable: false),
  };
}

class AiCoachReply {
  const AiCoachReply({
    required this.message,
    this.suggestions = const [],
    this.responseType,
    this.model,
    this.metadata = const {},
  });

  final String message;
  final List<String> suggestions;
  final String? responseType;
  final String? model;
  final Map<String, Object?> metadata;

  factory AiCoachReply.fromJson(Map<String, Object?> json) {
    final answer = json['answer'];
    if (answer is! String || answer.trim().isEmpty) {
      throw const FormatException('AI cevabında answer alanı bulunamadı.');
    }
    final rawSuggestions = json['suggestions'];
    return AiCoachReply(
      message: answer.trim(),
      suggestions: rawSuggestions is List
          ? rawSuggestions
                .whereType<String>()
                .map((item) => item.trim())
                .where((item) => item.isNotEmpty)
                .take(3)
                .toList(growable: false)
          : const [],
      responseType: json['response_type'] as String?,
      model: json['model'] as String?,
      metadata: json['metadata'] is Map
          ? (json['metadata'] as Map).map(
              (key, value) => MapEntry(key.toString(), value),
            )
          : const {},
    );
  }
}

class AiCoachConversationTurn {
  const AiCoachConversationTurn({required this.role, required this.message});

  final String role;
  final String message;

  Map<String, String> toJson() => {'role': role, 'message': message};
}

abstract interface class AiCoachService {
  Future<Result<AiCoachReply>> answer(AiCoachPrompt prompt);
}
