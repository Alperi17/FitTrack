import 'dart:io';

import 'package:supabase/supabase.dart';

Future<void> main() async {
  const url = String.fromEnvironment('SUPABASE_URL');
  const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  if (url.isEmpty || publishableKey.isEmpty) {
    throw StateError(
      'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be provided.',
    );
  }

  final client = SupabaseClient(url, publishableKey);
  try {
    final rows = await client
        .from('exercises')
        .select('slug')
        .limit(1)
        .timeout(const Duration(seconds: 20));

    if (rows.isEmpty) {
      throw StateError(
        'Supabase connection succeeded, but exercises is empty.',
      );
    }

    stdout.writeln('Supabase connection succeeded: ${rows.first['slug']}');
  } on PostgrestException catch (error) {
    if (error.code != '42501') {
      rethrow;
    }

    stdout.writeln(
      'Supabase connection succeeded; anonymous catalog access is blocked.',
    );
  } finally {
    await client.dispose();
  }
}
