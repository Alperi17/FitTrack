import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AiCoachFunctionClient {
  Future<Map<String, Object?>> invoke(Map<String, Object?> payload);
}

class SupabaseAiCoachFunctionClient implements AiCoachFunctionClient {
  const SupabaseAiCoachFunctionClient(this._client);

  static const functionName = 'ai-coach';
  final SupabaseClient _client;

  @override
  Future<Map<String, Object?>> invoke(Map<String, Object?> payload) async {
    final response = await _client.functions.invoke(functionName, body: payload);
    final data = response.data;
    if (data is! Map) {
      throw const FormatException('AI servisi geçersiz cevap döndürdü.');
    }
    return data.map((key, value) => MapEntry(key.toString(), value));
  }
}

class SupabaseAiCoachService implements AiCoachService {
  const SupabaseAiCoachService(
    this._client, {
    this.timeout = const Duration(seconds: 30),
  });

  final AiCoachFunctionClient _client;
  final Duration timeout;

  @override
  Future<Result<AiCoachReply>> answer(AiCoachPrompt prompt) async {
    try {
      final data = await _client.invoke(prompt.toJson()).timeout(timeout);
      return Success(AiCoachReply.fromJson(data));
    } on TimeoutException catch (error, stackTrace) {
      return Failure(
        UnknownAppException(
          'AI Coach yanıt vermek için çok uzun sürdü. Tekrar deneyin.',
          code: 'ai_timeout',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    } on FunctionException catch (error, stackTrace) {
      if (error.status == 401 || error.status == 403) {
        return Failure(
          AuthenticationException(
            'AI Coach için oturumunuz doğrulanamadı.',
            code: 'ai_authentication_failed',
            cause: error,
            stackTrace: stackTrace,
          ),
        );
      }
      return Failure(
        UnknownAppException(
          _functionMessage(error),
          code: 'ai_service_error',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    } on FormatException catch (error, stackTrace) {
      return Failure(
        UnknownAppException(
          'AI Coach cevabı işlenemedi. Tekrar deneyin.',
          code: 'ai_invalid_response',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    } on Object catch (error, stackTrace) {
      return Failure(
        UnknownAppException(
          'AI Coach şu anda kullanılamıyor. Tekrar deneyin.',
          code: 'ai_unavailable',
          cause: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  String _functionMessage(FunctionException error) {
    if (error.status == 429) {
      return 'Çok hızlı mesaj gönderildi. Kısa bir süre sonra tekrar deneyin.';
    }
    if (error.status == 504) {
      return 'AI Coach yanıt vermek için çok uzun sürdü. Tekrar deneyin.';
    }
    if (error.status == 503) {
      return 'AI Coach henüz yapılandırılmamış veya geçici olarak kullanılamıyor.';
    }
    return 'AI Coach isteği tamamlanamadı. Tekrar deneyin.';
  }
}
