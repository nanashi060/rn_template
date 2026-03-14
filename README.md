# React Native / Expo App Template

React Native + Expo (managed workflow) をベースにした、App Store / Google Play へのリリースまで対応したアプリ開発テンプレート。

## Stack

| カテゴリ | 技術 |
|----------|------|
| フレームワーク | React Native + Expo (managed workflow) |
| ルーティング | Expo Router |
| ビルド・配布 | EAS Build / EAS Submit |
| リリース自動化 | Fastlane + Fastlane Match |
| E2E テスト | Detox |
| ローカライゼーション | expo-localization + i18n-js |

## ディレクトリ構成

```
├── src/
│   ├── app/          # Expo Router のルート
│   ├── components/   # 共通コンポーネント
│   ├── hooks/        # カスタムフック
│   ├── store/        # 状態管理（Zustand）
│   ├── services/     # API クライアント
│   ├── types/        # TypeScript 型定義
│   └── utils/        # ユーティリティ関数
├── i18n/
│   ├── ja.json       # 日本語リソース
│   └── en.json       # 英語リソース
├── fastlane/         # Fastlane 設定（証明書・スクリーンショット・提出）
├── docs/             # ガイド・スクリーンショット生成スクリプト
└── tasks/            # AI エージェント用タスク管理
```

## セットアップ

```bash
# 依存関係インストール
npm install
bundle install   # Fastlane 用

# 開発サーバー起動
npx expo start

# iOS シミュレータで起動
npx expo run:ios

# Android エミュレータで起動
npx expo run:android
```

EAS のセットアップ手順は [`docs/eas-setup-guide.md`](docs/eas-setup-guide.md) を参照。

## ビルド・配布

```bash
# テスト配布（TestFlight / 内部テスト）
eas build --platform ios --profile preview
eas build --platform android --profile preview

# 本番ビルド
eas build --platform all --profile production

# App Store / Google Play 提出
eas submit --platform ios
eas submit --platform android
```

## テスト

```bash
make test           # ユニット・インテグレーションテスト
make test-e2e       # E2E テスト（Detox、iOS Simulator）
make lint           # Lint
make typecheck      # 型チェック
```

## App Store スクリーンショット生成

Detox + Python スクリプトでスクリーンショットを自動生成し、Fastlane 経由で App Store Connect にアップロードする。

```bash
make screenshots          # 撮影→加工→配置（一括）
make screenshots-upload   # App Store Connect にアップロード
```

## リリース手順

1. `fastlane/metadata/ja/release_notes.txt` と `en-US/release_notes.txt` を更新
2. `app.json` の `version` を更新
3. `bundle exec fastlane ios validate_release_metadata` でメタデータ検証
4. `eas submit --platform ios` / `eas submit --platform android` で提出

## ローカライゼーション

- `i18n/ja.json` と `i18n/en.json` を**必ず同時に**更新する
- App Store / Google Play メタデータは `fastlane/metadata/ja/` と `fastlane/metadata/en-US/` を同時更新

## AI エージェント向け情報

このテンプレートは Claude Code + Codex での開発を想定している。詳細は [`CLAUDE.md`](CLAUDE.md) を参照。

利用可能な Agent Skills:

| Skills | カバー範囲 |
|--------|-----------|
| expo/skills | Expo SDK・EAS・Expo Router |
| callstack/react-native-best-practices | FPS・TTI・バンドル・メモリ・アニメーション最適化 |
| vercel-labs/react-native-skills | リストパフォーマンス・アニメーション・ナビゲーション |
