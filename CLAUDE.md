# CLAUDE.md

This file provides guidance to Claude Code when working with code in this repository.

## Session Continuity

- **セッション開始時は必ず `tasks/todo.md` と `tasks/lessons.md` を読む**（進捗と教訓を確認してから着手）
- タスク完了・進捗変化があれば `tasks/todo.md` を更新する
- 問題を解決したら `tasks/lessons.md` に短いルールを追記する

## Conversation Guidelines

- 常に日本語で会話する

## Collaboration Workflow

- リサーチ、要件整理、設計案作成は Claude が担当する
- 設計の最終決定前に Codex へ相談し、実装可能性、工数、テスト戦略を確認する
- 実装、テスト、リファクタ、レビュー指摘対応は Codex が担当する
- Claude は実装を開始せず、Codex 向けのハンドオフ資料作成に専念する
- ハンドオフ時は「背景/目的、決定事項、未決事項、受け入れ基準、対象ファイル、テスト観点」を必ず含める

## Testing & Verification

- シミュレータ・エミュレータの操作や動作確認はユーザーが行う
- Claude はビルド確認（`eas build --local` 等）までを担当し、UI の目視確認はユーザーに任せる

## Build Commands

```bash
# 依存関係インストール
npm install

# 開発サーバー起動
npx expo start

# iOS シミュレータで起動
npx expo run:ios

# Android エミュレータで起動
npx expo run:android

# EAS ビルド（TestFlight/内部テスト用）
eas build --platform ios --profile preview
eas build --platform android --profile preview

# EAS ビルド（本番用）
eas build --platform all --profile production

# ユニットテスト
npm test

# E2E テスト（Detox）
npx detox build --configuration ios.sim.debug
npx detox test --configuration ios.sim.debug
```

## Architecture

**Stack**: React Native + Expo (managed workflow)

<!-- プロジェクト固有のアーキテクチャをここに記述 -->

```
src/
├── app/              # Expo Router のルート
├── components/       # 共通コンポーネント
├── hooks/            # カスタムフック
├── store/            # 状態管理（Zustand 等）
├── services/         # API クライアント等
├── types/            # TypeScript 型定義
└── utils/            # ユーティリティ関数
```

## Agent Skills

以下の Skills が利用可能。React Native / Expo 関連の実装・最適化時に自動参照される。

| Skills | 提供元 | カバー範囲 |
|--------|--------|-----------|
| `expo` | expo/skills | Expo SDK・EAS・Expo Router のベストプラクティス |
| `react-native-best-practices` | callstackincubator/agent-skills | FPS・TTI・バンドルサイズ・メモリ・アニメーション最適化 |
| `vercel-react-native-skills` | vercel-labs/agent-skills | リストパフォーマンス・アニメーション・ナビゲーション・状態管理 |

> **優先順位**: パフォーマンス問題は Callstack skills → Vercel skills の順で参照。Expo 固有の設定は expo skills を参照。

## Agent Team & Whiteboard

エージェントチーム（TeamCreate）でタスクを実行する際は、**ホワイトボード**（共有 Markdown ファイル）を使って知識を共有する。

- **ファイル配置**: `tasks/whiteboard-{チーム名}.md`
- **チーム作成時**: リーダーがホワイトボードを作成し、Goal・Team Structure・Key Questions を記入する
- **作業開始前**: 各エージェントはホワイトボードを必ず読んでから着手する
- **作業完了後**: 各エージェントは自分のセクションに発見事項・進捗・懸念点を書き込む
- **チーム終了時**: リーダーが結論セクションを記入し、必要なら `tasks/todo.md` に反映する

## ローカライゼーション（日英対応）

- `i18n/ja.json` と `i18n/en.json` を必ず同時に更新する
- `i18next` または `expo-localization` + `i18n-js` を使用
- App Store / Google Play メタデータは `fastlane/metadata/ja/` と `fastlane/metadata/en-US/` を同時更新

## リリース時チェックリスト

1. `fastlane/metadata/ja/release_notes.txt` と `en-US/release_notes.txt` を更新
2. `app.json` の `version` を更新
3. `bundle exec fastlane ios validate_release_metadata` でメタデータ検証
4. `eas submit --platform ios` / `eas submit --platform android` で提出
