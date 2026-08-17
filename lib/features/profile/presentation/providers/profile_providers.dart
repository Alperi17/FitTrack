import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/profile/data/repositories/supabase_profile_repository.dart';
import 'package:fittrack/features/profile/data/services/profile_service.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileServiceProvider = Provider<ProfileDataSource>((ref) {
  return ProfileService(ref.watch(supabaseClientProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return SupabaseProfileRepository(ref.watch(profileServiceProvider));
});

final profileSnapshotProvider = FutureProvider<ProfileSnapshot>((ref) async {
  final result = await ref
      .watch(profileRepositoryProvider)
      .getProfileSnapshot();
  return switch (result) {
    Success<ProfileSnapshot>(:final data) => data,
    Failure<ProfileSnapshot>(:final error) => throw error,
  };
});
