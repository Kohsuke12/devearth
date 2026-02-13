import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/guest/guest_identity_service.dart';
import '../tasks/task_repository.dart';
import 'models/project_config.dart';

class DynamicProjectPage extends ConsumerWidget {
  const DynamicProjectPage({super.key, required this.project});

  final Map<String, dynamic> project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ProjectConfig.fromJson(
      (project['config_json'] as Map<String, dynamic>? ?? {}),
    );
    final projectId = project['id'].toString();
    final tasksStream = ref.watch(_tasksProvider(projectId));

    return Theme(
      data: _themeFromName(config.theme, Theme.of(context)),
      child: Scaffold(
        appBar: AppBar(title: Text(config.appName)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showCreateTaskDialog(context, ref, projectId),
          icon: const Icon(Icons.add),
          label: const Text('タスク作成'),
        ),
        body: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('アプリ種別: ${config.appType}'),
                    Text('テーマ: ${config.theme}'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: config.pages.map((e) => Chip(label: Text(e))).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...config.pages.map((page) {
              final sections = config.sectionsByPage[page] ?? const <String>[];
              return Card(
                child: ListTile(
                  title: Text(page),
                  subtitle: Text('sections: ${sections.join(', ')}'),
                ),
              );
            }),
            const SizedBox(height: 8),
            const Text('タスク一覧', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            tasksStream.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('タスクはまだありません。'),
                    ),
                  );
                }
                return Column(
                  children: tasks.map((task) {
                    return Card(
                      child: ListTile(
                        title: Text(task['title']?.toString() ?? ''),
                        subtitle: Text(task['description']?.toString() ?? ''),
                        trailing: const Icon(Icons.chat_bubble_outline),
                        onTap: () => _openComments(context, ref, task),
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('タスク取得エラー: $e'),
            ),
          ],
        ),
      ),
    );
  }

  ThemeData _themeFromName(String theme, ThemeData base) {
    final seed = switch (theme) {
      'サイバーパンク' => const Color(0xFF00E5FF),
      '優しい' => const Color(0xFFFFB4A2),
      _ => const Color(0xFF1565C0),
    };
    return ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed));
  }

  Future<void> _showCreateTaskDialog(
    BuildContext context,
    WidgetRef ref,
    String projectId,
  ) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('タスク作成'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'タイトル'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: '説明'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () async {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                final guestUuid = await ref.read(guestUuidProvider.future);
                await ref.read(taskRepositoryProvider).createTask(
                      projectId: projectId,
                      title: title,
                      description: descController.text.trim(),
                      guestUuid: guestUuid,
                    );
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('作成'),
            ),
          ],
        );
      },
    );
  }

  void _openComments(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> task,
  ) {
    final taskId = task['id'].toString();
    final commentController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 12,
            right: 12,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 12,
          ),
          child: SizedBox(
            height: 400,
            child: Column(
              children: [
                Text('コメント: ${task['title'] ?? ''}'),
                const SizedBox(height: 12),
                Expanded(
                  child: Consumer(
                    builder: (context, ref, _) {
                      final comments = ref.watch(_commentsProvider(taskId));
                      return comments.when(
                        data: (rows) => ListView.builder(
                          itemCount: rows.length,
                          itemBuilder: (_, index) {
                            final row = rows[index];
                            return ListTile(
                              dense: true,
                              title: Text(row['content']?.toString() ?? ''),
                            );
                          },
                        ),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Text('コメント取得エラー: $e'),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: const InputDecoration(hintText: 'コメントを入力'),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        final content = commentController.text.trim();
                        if (content.isEmpty) return;
                        final guestUuid = await ref.read(guestUuidProvider.future);
                        await ref.read(taskRepositoryProvider).createComment(
                              taskId: taskId,
                              content: content,
                              guestUuid: guestUuid,
                            );
                        commentController.clear();
                      },
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final _tasksProvider = StreamProvider.family<List<Map<String, dynamic>>, String>(
  (ref, projectId) {
    return ref.watch(taskRepositoryProvider).watchTasks(projectId: projectId);
  },
);

final _commentsProvider =
    StreamProvider.family<List<Map<String, dynamic>>, String>((ref, taskId) {
  return ref.watch(taskRepositoryProvider).watchComments(taskId: taskId);
});
