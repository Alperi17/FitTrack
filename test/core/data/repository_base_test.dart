import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

final class TestRepository extends RepositoryBase {
  const TestRepository();

  Future<Result<T>> run<T>(Future<T> Function() operation) {
    return guard(operation);
  }
}

void main() {
  const repository = TestRepository();

  test('basarili islemi Success sonucuna cevirir', () async {
    final result = await repository.run(() async => 42);

    expect(result, isA<Success<int>>());
    expect((result as Success<int>).data, 42);
  });

  test('bilinmeyen hatayi uygulama hatasina cevirir', () async {
    final result = await repository.run<int>(() async => throw StateError('x'));

    expect(result, isA<Failure<int>>());
    expect((result as Failure<int>).error, isA<UnknownAppException>());
  });
}
