import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_error_mapper.dart';

abstract class RepositoryBase {
  const RepositoryBase();

  Future<Result<T>> guard<T>(Future<T> Function() operation) async {
    try {
      return Success(await operation());
    } on Object catch (error, stackTrace) {
      return Failure(AppErrorMapper.map(error, stackTrace));
    }
  }
}
