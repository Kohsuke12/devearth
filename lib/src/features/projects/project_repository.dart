import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_provider.dart';
import 'models/project_config.dart';

final projectRepositoryProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ProjectRepository(client);
});

class ProjectRepository {
  ProjectRepository(this._client);

  final SupabaseClient? _client;

  Stream<List<Map<String, dynamic>>> watchProjects() {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }
    return client
        .from('projects')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) => rows.cast<Map<String, dynamic>>().toList());
  }

  Future<void> createProject({required ProjectConfig config}) async {
    final client = _requireClient();
    final ownerId = client.auth.currentUser?.id;
    if (ownerId == null) {
      throw StateError('オーナーログインが必要です。');
    }

    await client.from('projects').insert({
      'name': config.appName,
      'owner_id': ownerId,
      'app_type': config.appType,
      'theme': config.theme,
      'config_json': config.toJson(),
      'is_public': true,
    });
  }

  SupabaseClient _requireClient() {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase is not configured.');
    }
    return client;
  }
}

final projectsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(projectRepositoryProvider).watchProjects();
});
