# devearth MVP

Flutter + Supabase + Riverpod で構成した MVP アプリです。

## 実装済み要件

- iOS / Android 対応 Flutter 構成
- Riverpod 状態管理
- Supabase (Auth / Postgres / RLS)
- オーナーログイン + プロジェクト作成
- 5STEP オンボーディング
	- STEP1: アプリ種別（固定: タスク管理）
	- STEP2: デザインテーマ（サイバーパンク / 業務 / 優しい）
	- STEP3: ページ構成選択
	- STEP4: セクション構成選択
	- STEP5: アプリ名入力
- 設定 JSON 生成 + Supabase 保存
- JSON 設定に基づく動的 UI 表示
- ゲスト（未ログイン）閲覧 / タスク作成 / コメント
- ゲスト UUID 識別（端末保存）
- FCM トークン収集 + Supabase Edge Function 送信サンプル

## フォルダ構成

- `lib/src/core`: 環境変数、Supabase、通知、ゲスト識別
- `lib/src/features/auth`: ログイン/新規登録
- `lib/src/features/projects`: 一覧、5STEP作成、動的UI
- `lib/src/features/tasks`: タスク/コメントデータアクセス
- `supabase/migrations`: スキーマ + RLS
- `supabase/functions/send-push`: FCM送信サンプル

## セットアップ

1. 依存取得

```bash
flutter pub get
```

2. Supabase マイグレーション適用

```bash
supabase db push
```

3. 実行（必須 `dart-define`）

```bash
flutter run \
	--dart-define=SUPABASE_URL=YOUR_SUPABASE_URL \
	--dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

4. FCM 設定

- Flutter 側: `google-services.json` / `GoogleService-Info.plist` を追加
- Supabase Edge Function 側: `FCM_SERVER_KEY` を設定

## 主要ファイル

- `lib/main.dart`
- `lib/src/app.dart`
- `lib/src/features/projects/project_create_wizard_page.dart`
- `lib/src/features/projects/dynamic_project_page.dart`
- `lib/src/features/tasks/task_repository.dart`
- `supabase/migrations/20260213_000001_devearth_mvp.sql`

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
