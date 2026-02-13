import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/project_config.dart';
import 'project_repository.dart';

class ProjectCreateWizardPage extends ConsumerStatefulWidget {
  const ProjectCreateWizardPage({super.key});

  @override
  ConsumerState<ProjectCreateWizardPage> createState() =>
      _ProjectCreateWizardPageState();
}

class _ProjectCreateWizardPageState
    extends ConsumerState<ProjectCreateWizardPage> {
  int _step = 0;
  bool _saving = false;

  final _appNameController = TextEditingController();
  String _theme = '業務';
  final List<String> _pages = ['タスク一覧', '詳細'];
  final Map<String, List<String>> _sectionsByPage = {
    'タスク一覧': ['サマリー', 'フィルター', '表示形式'],
    '詳細': ['サマリー', 'コメント'],
  };

  static const _availablePages = ['タスク一覧', '詳細', 'メンバー', '設定'];
  static const _availableSections = ['サマリー', 'フィルター', '表示形式', 'コメント'];

  @override
  void dispose() {
    _appNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('プロジェクト作成 5STEP')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_step + 1) / 5),
            const SizedBox(height: 20),
            Expanded(child: _buildStepContent()),
            Row(
              children: [
                if (_step > 0)
                  OutlinedButton(
                    onPressed: _saving ? null : () => setState(() => _step -= 1),
                    child: const Text('戻る'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _saving ? null : _onNext,
                  child: Text(_step == 4 ? '作成' : '次へ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return const _StepCard(
          title: 'STEP1: アプリ種別',
          child: Text('MVPでは固定: タスク管理'),
        );
      case 1:
        return _StepCard(
          title: 'STEP2: デザインテーマ',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'サイバーパンク', label: Text('サイバーパンク')),
                  ButtonSegment(value: '業務', label: Text('業務')),
                  ButtonSegment(value: '優しい', label: Text('優しい')),
                ],
                selected: {_theme},
                onSelectionChanged: (selection) {
                  setState(() => _theme = selection.first);
                },
              ),
            ],
          ),
        );
      case 2:
        return _StepCard(
          title: 'STEP3: ページ構成',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availablePages.map((page) {
              final selected = _pages.contains(page);
              return FilterChip(
                label: Text(page),
                selected: selected,
                onSelected: (checked) {
                  setState(() {
                    if (checked) {
                      _pages.add(page);
                      _sectionsByPage.putIfAbsent(
                        page,
                        () => ['サマリー'],
                      );
                    } else {
                      _pages.remove(page);
                      _sectionsByPage.remove(page);
                    }
                  });
                },
              );
            }).toList(),
          ),
        );
      case 3:
        return _StepCard(
          title: 'STEP4: セクション構成',
          child: ListView(
            children: _pages.map((page) {
              final sections = _sectionsByPage.putIfAbsent(page, () => ['サマリー']);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(page, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _availableSections.map((section) {
                          final selected = sections.contains(section);
                          return FilterChip(
                            label: Text(section),
                            selected: selected,
                            onSelected: (checked) {
                              setState(() {
                                if (checked) {
                                  sections.add(section);
                                } else {
                                  sections.remove(section);
                                  if (sections.isEmpty) {
                                    sections.add('サマリー');
                                  }
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      case 4:
        return _StepCard(
          title: 'STEP5: アプリ名',
          child: TextField(
            controller: _appNameController,
            decoration: const InputDecoration(
              labelText: 'アプリ名',
              hintText: '例: devearth team tasks',
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _onNext() async {
    if (_step < 4) {
      setState(() => _step += 1);
      return;
    }

    final appName = _appNameController.text.trim();
    if (appName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('アプリ名を入力してください。')),
      );
      return;
    }

    final config = ProjectConfig(
      appType: 'タスク管理',
      theme: _theme,
      pages: _pages,
      sectionsByPage: _sectionsByPage,
      appName: appName,
    );

    setState(() => _saving = true);
    try {
      await ref.read(projectRepositoryProvider).createProject(config: config);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('作成失敗: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
