import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:fittrack/features/ai_coach/presentation/providers/ai_coach_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aynı request için context sonucunu cacheler', () async {
    final repository = _Repository(Success(_context));
    final container = ProviderContainer(
      overrides: [aiCoachRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    const request = AiCoachContextRequest.forExercise('bench press');
    final subscription = container.listen(
      aiCoachContextProvider(request),
      (_, _) {},
    );
    addTearDown(subscription.close);

    final first = await container.read(aiCoachContextProvider(request).future);
    final second = await container.read(aiCoachContextProvider(request).future);

    expect(first, same(second));
    expect(repository.builds, 1);
  });

  test('repository hatasını provider error durumuna taşır', () async {
    final repository = _Repository(
      const Failure(UnknownAppException('Context oluşturulamadı')),
    );
    final container = ProviderContainer(
      overrides: [aiCoachRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    const request = AiCoachContextRequest();
    final subscription = container.listen(
      aiCoachContextProvider(request),
      (_, _) {},
    );
    addTearDown(subscription.close);

    await expectLater(
      container.read(aiCoachContextProvider(request).future),
      throwsA(isA<UnknownAppException>()),
    );
    expect(container.read(aiCoachContextProvider(request)).hasError, isTrue);
  });
}

final _context = AiCoachContext(
  generatedAt: DateTime.utc(2026, 8, 13),
  exercisePerformances: [],
);

class _Repository implements AiCoachRepository {
  _Repository(this.result);

  final Result<AiCoachContext> result;
  int builds = 0;

  @override
  Future<Result<AiCoachReply>> answer(AiCoachQuestion question) =>
      throw UnimplementedError();

  @override
  Future<Result<AiCoachContext>> buildContext(
    AiCoachContextRequest request,
  ) async {
    builds++;
    return result;
  }
}
