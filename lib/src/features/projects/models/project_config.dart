class ProjectConfig {
  ProjectConfig({
    required this.appType,
    required this.theme,
    required this.pages,
    required this.sectionsByPage,
    required this.appName,
  });

  final String appType;
  final String theme;
  final List<String> pages;
  final Map<String, List<String>> sectionsByPage;
  final String appName;

  Map<String, dynamic> toJson() {
    return {
      'appType': appType,
      'theme': theme,
      'pages': pages,
      'sectionsByPage': sectionsByPage,
      'appName': appName,
    };
  }

  factory ProjectConfig.fromJson(Map<String, dynamic> json) {
    return ProjectConfig(
      appType: (json['appType'] ?? 'タスク管理') as String,
      theme: (json['theme'] ?? '業務') as String,
      pages: (json['pages'] as List<dynamic>? ?? ['タスク一覧'])
          .map((e) => e.toString())
          .toList(),
      sectionsByPage: (json['sectionsByPage'] as Map<String, dynamic>? ?? {})
          .map(
        (key, value) => MapEntry(
          key,
          (value as List<dynamic>).map((e) => e.toString()).toList(),
        ),
      ),
      appName: (json['appName'] ?? 'devearth app') as String,
    );
  }
}
