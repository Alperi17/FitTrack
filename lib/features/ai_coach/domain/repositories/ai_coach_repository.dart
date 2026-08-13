import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';

class AiCoachQuestion {
  const AiCoachQuestion({required this.message, this.history = const []});

  final String message;
  final List<AiCoachConversationTurn> history;
}

abstract interface class AiCoachRepository {
  Future<Result<AiCoachContext>> buildContext(AiCoachContextRequest request);

  Future<Result<AiCoachReply>> answer(AiCoachQuestion question);
}
