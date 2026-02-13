import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_provider.dart';

final taskRepositoryProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return TaskRepository(client);
});

class TaskRepository {
  TaskRepository(this._client);

  final SupabaseClient? _client;

  Stream<List<Map<String, dynamic>>> watchTasks({required String projectId}) {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }
    return client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('project_id', projectId)
        .order('created_at', ascending: false)
        .map((rows) => rows.cast<Map<String, dynamic>>().toList());
  }

  Stream<List<Map<String, dynamic>>> watchComments({required String taskId}) {
    final client = _client;
    if (client == null) {
      return Stream.value([]);
    }
    return client
        .from('comments')
        .stream(primaryKey: ['id'])
        .eq('task_id', taskId)
        .order('created_at')
        .map((rows) => rows.cast<Map<String, dynamic>>().toList());
  }

  Future<void> createTask({
    required String projectId,
    required String title,
    String? description,
    required String guestUuid,
  }) async {
    final client = _requireClient();
    await client.from('tasks').insert({
      'project_id': projectId,
      'title': title,
      'description': description,
      'created_by_user_id': client.auth.currentUser?.id,
      'created_by_guest_uuid': guestUuid,
    });
  }

  Future<void> createComment({
    required String taskId,
    required String content,
    required String guestUuid,
  }) async {
    final client = _requireClient();
    await client.from('comments').insert({
      'task_id': taskId,
      'content': content,
      'created_by_user_id': client.auth.currentUser?.id,
      'created_by_guest_uuid': guestUuid,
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
