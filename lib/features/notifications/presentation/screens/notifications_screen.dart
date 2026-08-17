import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:fittrack/features/notifications/presentation/providers/notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(notificationPreferencesProvider);
    final permission = ref.watch(notificationPermissionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: preferences.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AppErrorView(
          message: 'Bildirim tercihleri yüklenemedi.',
          onRetry: () {
            ref.invalidate(notificationPreferencesProvider);
            ref.invalidate(notificationPermissionProvider);
          },
        ),
        data: (data) => _NotificationPreferencesForm(
          key: ValueKey(data),
          initialPreferences: data,
          permission: permission,
        ),
      ),
    );
  }
}

class _NotificationPreferencesForm extends ConsumerStatefulWidget {
  const _NotificationPreferencesForm({
    super.key,
    required this.initialPreferences,
    required this.permission,
  });

  final NotificationPreferences initialPreferences;
  final AsyncValue<NotificationPermissionStatus> permission;

  @override
  ConsumerState<_NotificationPreferencesForm> createState() =>
      _NotificationPreferencesFormState();
}

class _NotificationPreferencesFormState
    extends ConsumerState<_NotificationPreferencesForm> {
  late NotificationPreferences _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialPreferences;
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(notificationControllerProvider);
    return ListView(
      key: const Key('notifications-success-view'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        _PermissionCard(
          permission: widget.permission,
          onOpenSettings: action.isLoading
              ? null
              : () => ref
                    .read(notificationControllerProvider.notifier)
                    .openNotificationSettings(),
        ),
        const SizedBox(height: 16),
        _ReminderCard(
          title: 'Antrenman Hatırlatması',
          subtitle: 'Günlük antrenman zamanını hatırlatır.',
          icon: Icons.fitness_center,
          enabled: _draft.workoutReminderEnabled,
          time: _draft.workoutReminderTime,
          switchKey: const Key('workout-reminder-toggle'),
          timeKey: const Key('workout-reminder-time'),
          onEnabledChanged: action.isLoading
              ? null
              : (value) => setState(
                  () => _draft = _draft.copyWith(workoutReminderEnabled: value),
                ),
          onTimeChanged: action.isLoading
              ? null
              : (time) => setState(
                  () => _draft = _draft.copyWith(workoutReminderTime: time),
                ),
        ),
        const SizedBox(height: 12),
        _ReminderCard(
          title: 'Öğün Hatırlatması',
          subtitle: 'Günlük öğün kaydını hatırlatır.',
          icon: Icons.restaurant_outlined,
          enabled: _draft.mealReminderEnabled,
          time: _draft.mealReminderTime,
          switchKey: const Key('meal-reminder-toggle'),
          timeKey: const Key('meal-reminder-time'),
          onEnabledChanged: action.isLoading
              ? null
              : (value) => setState(
                  () => _draft = _draft.copyWith(mealReminderEnabled: value),
                ),
          onTimeChanged: action.isLoading
              ? null
              : (time) => setState(
                  () => _draft = _draft.copyWith(mealReminderTime: time),
                ),
        ),
        const SizedBox(height: 12),
        _ReminderCard(
          title: 'Günlük Kalori Hatırlatması',
          subtitle: 'Kalori ve makro durumunu kontrol etmeyi hatırlatır.',
          icon: Icons.local_fire_department_outlined,
          enabled: _draft.dailyCalorieReminderEnabled,
          time: _draft.dailyCalorieReminderTime,
          switchKey: const Key('calorie-reminder-toggle'),
          timeKey: const Key('calorie-reminder-time'),
          onEnabledChanged: action.isLoading
              ? null
              : (value) => setState(
                  () => _draft = _draft.copyWith(
                    dailyCalorieReminderEnabled: value,
                  ),
                ),
          onTimeChanged: action.isLoading
              ? null
              : (time) => setState(
                  () =>
                      _draft = _draft.copyWith(dailyCalorieReminderTime: time),
                ),
        ),
        if (action.hasError) ...[
          const SizedBox(height: 12),
          Text(
            'Tercihler kaydedilemedi. Lütfen tekrar deneyin.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton.icon(
          key: const Key('save-notification-preferences'),
          onPressed: action.isLoading ? null : _save,
          icon: action.isLoading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Kaydet'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final saved = await ref
        .read(notificationControllerProvider.notifier)
        .save(_draft);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Bildirim tercihleri kaydedildi.'
              : 'Bildirim tercihleri kaydedilemedi.',
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.permission, this.onOpenSettings});

  final AsyncValue<NotificationPermissionStatus> permission;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final granted = permission.value == NotificationPermissionStatus.granted;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            granted
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            color: granted ? colors.primary : colors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permission.isLoading
                      ? 'Bildirim izni kontrol ediliyor'
                      : granted
                      ? 'Bildirim izni açık'
                      : 'Bildirim izni kapalı',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (!permission.isLoading && !granted)
                  Text(
                    'Hatırlatmaları almak için sistem iznini açın.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          if (!permission.isLoading && !granted)
            IconButton(
              key: const Key('open-notification-settings'),
              tooltip: 'Bildirim ayarlarını aç',
              onPressed: onOpenSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.enabled,
    required this.time,
    required this.switchKey,
    required this.timeKey,
    required this.onEnabledChanged,
    required this.onTimeChanged,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool enabled;
  final NotificationTime time;
  final Key switchKey;
  final Key timeKey;
  final ValueChanged<bool>? onEnabledChanged;
  final ValueChanged<NotificationTime>? onTimeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          SwitchListTile(
            key: switchKey,
            contentPadding: EdgeInsets.zero,
            secondary: Icon(icon),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(subtitle),
            value: enabled,
            onChanged: onEnabledChanged,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              key: timeKey,
              onPressed: onTimeChanged == null
                  ? null
                  : () => _pickTime(context),
              icon: const Icon(Icons.schedule_outlined),
              label: Text(time.format()),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
      helpText: '$title saatini seç',
      cancelText: 'Vazgeç',
      confirmText: 'Tamam',
    );
    if (selected != null) {
      onTimeChanged?.call(
        NotificationTime(hour: selected.hour, minute: selected.minute),
      );
    }
  }
}
