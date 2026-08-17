import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';

abstract interface class NotificationRepository {
  Future<Result<NotificationPreferences>> getPreferences();

  Future<Result<void>> updatePreferences(NotificationPreferences preferences);
}
