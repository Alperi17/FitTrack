import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/presentation/providers/profile_providers.dart';
import 'package:fittrack/features/profile/presentation/widgets/profile_edit_sheets.dart';
import 'package:fittrack/features/profile/presentation/widgets/profile_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.fallbackEmail, this.onSignOut});

  final String? fallbackEmail;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileSnapshotProvider);
    final auth = ref.watch(authControllerProvider);
    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Profil bilgileri yüklenemedi.',
        onRetry: () => ref.invalidate(profileSnapshotProvider),
      ),
      data: (data) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileSnapshotProvider);
          await ref.read(profileSnapshotProvider.future);
        },
        child: ListView(
          key: const Key('profile-success-view'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Text(
              'Profil',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            _ProfileHeader(profile: data, email: data.email ?? fallbackEmail),
            const SizedBox(height: 20),
            _PersonalCard(profile: data),
            const SizedBox(height: 16),
            _TargetsCard(profile: data),
            const SizedBox(height: 16),
            _AccountCard(
              email: data.email ?? fallbackEmail,
              isLoading: auth.isLoading,
              errorMessage: auth.error?.message,
              onPasswordReset: () => _requestPasswordReset(
                context,
                ref,
                data.email ?? fallbackEmail,
              ),
              onSignOut:
                  onSignOut ??
                  () => ref.read(authControllerProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _requestPasswordReset(
    BuildContext context,
    WidgetRef ref,
    String? email,
  ) async {
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şifre bağlantısı için e-posta bulunamadı.'),
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Şifre güvenliği'),
        content: Text(
          '$email adresine şifre yenileme bağlantısı gönderilsin mi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bağlantı gönder'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: email);
    if (!context.mounted) return;
    final state = ref.read(authControllerProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.error == null
              ? 'Şifre yenileme bağlantısı gönderildi.'
              : 'Şifre yenileme bağlantısı gönderilemedi.',
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile, required this.email});

  final ProfileSnapshot profile;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final name = profile.displayName?.trim();
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(
            _initials(name),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name == null || name.isEmpty ? 'FitTrack kullanıcısı' : name,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                email ?? 'E-posta belirtilmedi',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _initials(String? name) {
    final parts = name
        ?.split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts == null || parts.isEmpty) return 'FT';
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }
}

class _PersonalCard extends StatelessWidget {
  const _PersonalCard({required this.profile});

  final ProfileSnapshot profile;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Kişisel bilgiler',
      action: TextButton.icon(
        key: const Key('edit-basic-profile'),
        onPressed: () => showBasicProfileSheet(context, profile),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Düzenle'),
      ),
      children: [
        _InfoRow(label: 'Ad', value: _text(profile.displayName)),
        _InfoRow(
          label: 'Cinsiyet',
          value: ProfileLabels.gender(profile.gender),
        ),
        _InfoRow(label: 'Doğum tarihi', value: _birthDate(profile.birthDate)),
        _InfoRow(label: 'Boy', value: _unit(profile.heightCm, 'cm')),
        _InfoRow(
          label: 'Güncel kilo',
          value: _unit(profile.currentWeightKg, 'kg'),
        ),
        _InfoRow(
          label: 'Hedef kilo',
          value: _unit(profile.targetWeightKg, 'kg'),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const Key('update-profile-weight'),
            onPressed: () => showWeightSheet(context, profile),
            icon: const Icon(Icons.monitor_weight_outlined),
            label: const Text('Kilo güncelle'),
          ),
        ),
      ],
    );
  }
}

class _TargetsCard extends StatelessWidget {
  const _TargetsCard({required this.profile});

  final ProfileSnapshot profile;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Hedefler',
      action: TextButton.icon(
        key: const Key('edit-profile-targets'),
        onPressed: () => showTargetsSheet(context, profile),
        icon: const Icon(Icons.tune, size: 18),
        label: const Text('Düzenle'),
      ),
      children: [
        _InfoRow(
          label: 'Ana hedef',
          value: ProfileLabels.goal(profile.mainGoal),
        ),
        _InfoRow(
          label: 'Antrenman seviyesi',
          value: ProfileLabels.trainingLevel(profile.trainingLevel),
        ),
        _InfoRow(
          label: 'Haftalık antrenman',
          value: profile.weeklyTrainingFrequency == null
              ? 'Belirtilmedi'
              : '${profile.weeklyTrainingFrequency} gün',
        ),
        _InfoRow(
          label: 'Aktivite seviyesi',
          value: ProfileLabels.activityLevel(profile.dailyActivityLevel),
        ),
        _InfoRow(
          label: 'Günlük kalori',
          value: profile.dailyCalorieTarget == null
              ? 'Belirtilmedi'
              : '${profile.dailyCalorieTarget} kcal',
        ),
        _InfoRow(label: 'Protein', value: _unit(profile.proteinTargetG, 'g')),
        _InfoRow(
          label: 'Karbonhidrat',
          value: _unit(profile.carbohydrateTargetG, 'g'),
        ),
        _InfoRow(label: 'Yağ', value: _unit(profile.fatTargetG, 'g')),
        _InfoRow(label: 'Su hedefi', value: '${profile.waterTargetMl} ml'),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.email,
    required this.isLoading,
    required this.errorMessage,
    required this.onPasswordReset,
    required this.onSignOut,
  });

  final String? email;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onPasswordReset;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Hesap',
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.lock_reset_outlined),
          title: const Text('Şifre güvenliği'),
          subtitle: Text(email ?? 'E-posta belirtilmedi'),
          trailing: const Icon(Icons.chevron_right),
          onTap: isLoading ? null : onPasswordReset,
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('profile-sign-out'),
            onPressed: isLoading ? null : onSignOut,
            icon: isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
            label: const Text('Çıkış yap'),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.action,
  });

  final String title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

String _text(String? value) =>
    value == null || value.trim().isEmpty ? 'Belirtilmedi' : value;

String _unit(num? value, String unit) {
  if (value == null) return 'Henüz eklenmedi';
  final number = value.toDouble();
  final formatted = number == number.roundToDouble()
      ? number.round().toString()
      : number.toStringAsFixed(1);
  return '$formatted $unit';
}

String _birthDate(DateTime? value) {
  if (value == null) return 'Belirtilmedi';
  final now = DateTime.now();
  var age = now.year - value.year;
  if (now.month < value.month ||
      (now.month == value.month && now.day < value.day)) {
    age--;
  }
  return '${value.day.toString().padLeft(2, '0')}.'
      '${value.month.toString().padLeft(2, '0')}.${value.year} ($age yaş)';
}
