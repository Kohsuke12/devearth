import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/guest/guest_identity_service.dart';
import '../../core/supabase/supabase_provider.dart';
import '../auth/auth_controller.dart';
import '../auth/login_page.dart';
import 'dynamic_project_page.dart';
import 'project_create_wizard_page.dart';
import 'project_repository.dart';

class ProjectListPage extends ConsumerWidget {
  const ProjectListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsStreamProvider);
    final userId = ref.watch(authUserIdProvider);
    final guestUuidAsync = ref.watch(guestUuidProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('devearth'),
        actions: [
          IconButton(
            onPressed: () async {
              if (userId == null) {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
                return;
              }
              await ref.read(authControllerProvider).signOut();
            },
            icon: Icon(userId == null ? Icons.login : Icons.logout),
          ),
          IconButton(
            onPressed: () async {
              if (userId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('オーナーのみ作成できます。ログインしてください。')),
                );
                return;
              }
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProjectCreateWizardPage()),
              );
            },
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: guestUuidAsync.when(
              data: (guestUuid) => Text('ゲスト識別子: $guestUuid'),
              loading: () => const Text('ゲスト識別子を準備中...'),
              error: (e, _) => Text('ゲスト識別子エラー: $e'),
            ),
          ),
          Expanded(
            child: projectsAsync.when(
              data: (projects) {
                if (projects.isEmpty) {
                  return const Center(child: Text('プロジェクトがありません'));
                }
                return ListView.separated(
                  itemCount: projects.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    final name = project['name']?.toString() ?? 'untitled';
                    final theme = project['theme']?.toString() ?? '業務';
                    return ListTile(
                      title: Text(name),
                      subtitle: Text('theme: $theme'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DynamicProjectPage(project: project),
                          ),
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('読み込みエラー: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
