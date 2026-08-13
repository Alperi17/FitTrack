import 'dart:async';
import 'dart:convert';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/ai_coach/data/services/supabase_ai_coach_service.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('SupabaseAiCoachService', () {
    test('context ve konuşma geçmişini AI requestine aktarır', () async {
      final client = _FunctionClient({
        'answer': 'Bugün 400 kcal kaldı.',
        'suggestions': ['Öğün öner'],
        'response_type': 'nutrition',
        'model': 'gemini-test',
        'metadata': {'food_ids': ['food-1'], 'confidence': 'high'},
      });
      final service = SupabaseAiCoachService(client);

      final result = await service.answer(
        AiCoachPrompt(
          question: 'Bugün kaç kalorim kaldı?',
          context: _context,
          history: const [
            AiCoachConversationTurn(role: 'user', message: 'Merhaba'),
          ],
        ),
      );

      expect(result, isA<Success<AiCoachReply>>());
      final reply = (result as Success<AiCoachReply>).data;
      expect(reply.message, 'Bugün 400 kcal kaldı.');
      expect(reply.suggestions, ['Öğün öner']);
      expect(reply.responseType, 'nutrition');
      expect(reply.metadata['food_ids'], ['food-1']);
      expect(reply.metadata['confidence'], 'high');
      expect(client.payload?['context'], _context.toJson());
      expect(client.payload?['history'], hasLength(1));
    });

    test('empty context ile cevap alabilir', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient({'answer': 'Henüz yeterli veri yok.'}),
      );
      final result = await service.answer(
        AiCoachPrompt(question: 'Durumum ne?', context: _emptyContext),
      );
      expect((result as Success<AiCoachReply>).data.message, contains('veri'));
    });

    test('geçersiz response failure döndürür', () async {
      final service = SupabaseAiCoachService(_FunctionClient({'answer': ''}));
      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );
      expect((result as Failure<AiCoachReply>).error.code, 'ai_invalid_response');
    });

    test('timeout failure döndürür', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient(null, neverComplete: true),
        timeout: const Duration(milliseconds: 5),
      );
      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );
      expect((result as Failure<AiCoachReply>).error.code, 'ai_timeout');
    });

    test('authentication failure güvenli hataya çevrilir', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient(
          null,
          error: const FunctionsHttpException(status: 401),
        ),
      );
      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );
      expect(
        (result as Failure<AiCoachReply>).error,
        isA<AuthenticationException>(),
      );
    });

    test('429 rate limit kullanıcıya anlaşılır mesaj döndürür', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient(
          null,
          error: const FunctionsHttpException(status: 429),
        ),
      );

      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );

      final error = (result as Failure<AiCoachReply>).error;
      expect(error.code, 'ai_service_error');
      expect(error.message, contains('hızlı'));
    });

    test('504 provider timeout kullanıcıya anlaşılır mesaj döndürür', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient(
          null,
          error: const FunctionsHttpException(status: 504),
        ),
      );

      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );

      final error = (result as Failure<AiCoachReply>).error;
      expect(error.code, 'ai_service_error');
      expect(error.message, contains('uzun sürdü'));
    });

    test('502 provider failure güvenli genel mesaja çevrilir', () async {
      final service = SupabaseAiCoachService(
        _FunctionClient(
          null,
          error: const FunctionsHttpException(status: 502),
        ),
      );

      final result = await service.answer(
        AiCoachPrompt(question: 'Test', context: _context),
      );

      final error = (result as Failure<AiCoachReply>).error;
      expect(error.code, 'ai_service_error');
      expect(error.message, contains('tamamlanamadı'));
    });

    test('request modeli hassas kimlik veya anahtar içermez', () {
      final encoded = jsonEncode(
        AiCoachPrompt(question: 'Test', context: _context).toJson(),
      ).toLowerCase();
      for (final forbidden in [
        'user_id',
        'email',
        'password',
        'access_token',
        'refresh_token',
        'service_role',
        'gemini_api_key',
      ]) {
        expect(encoded, isNot(contains(forbidden)));
      }
    });
  });
}

final _context = AiCoachContext(
  generatedAt: DateTime.utc(2026, 8, 13),
  nutrition: AiNutritionContext(
    date: DateTime.utc(2026, 8, 13),
    calories: const AiNutrientBalance(
      target: 2200,
      consumed: 1800,
      remaining: 400,
    ),
    protein: const AiNutrientBalance(
      target: 160,
      consumed: 120,
      remaining: 40,
    ),
    carbohydrate: const AiNutrientBalance(
      target: 250,
      consumed: 200,
      remaining: 50,
    ),
    fat: const AiNutrientBalance(target: 70, consumed: 55, remaining: 15),
    hasLoggedFood: true,
  ),
);

final _emptyContext = AiCoachContext(
  generatedAt: DateTime.utc(2026, 8, 13),
);

class _FunctionClient implements AiCoachFunctionClient {
  _FunctionClient(this.response, {this.error, this.neverComplete = false});

  final Map<String, Object?>? response;
  final Object? error;
  final bool neverComplete;
  Map<String, Object?>? payload;

  @override
  Future<Map<String, Object?>> invoke(Map<String, Object?> payload) {
    this.payload = payload;
    if (neverComplete) return Completer<Map<String, Object?>>().future;
    if (error != null) return Future.error(error!);
    return Future.value(response!);
  }
}
