# EAS (Expo Application Services) セットアップガイド

React Native + Expo アプリを TestFlight / Google Play に配布するまでの手順。

## 前提条件

- Expo アカウント作成済み（https://expo.dev）
- Apple Developer Program 登録済み
- Google Play Console 登録済み（Android 配布時）
- Node.js 18+ インストール済み

---

## Phase 1: EAS CLI セットアップ

```bash
npm install -g eas-cli
eas login
```

---

## Phase 2: プロジェクト初期化

```bash
# 新規 Expo プロジェクト
npx create-expo-app YOUR_APP_NAME --template

# EAS プロジェクトに紐付け
eas init
```

`eas.json` をプロジェクトルートに作成:

```json
{
  "cli": {
    "version": ">= 12.0.0"
  },
  "build": {
    "development": {
      "developmentClient": true,
      "distribution": "internal"
    },
    "preview": {
      "distribution": "internal",
      "ios": {
        "simulator": false
      }
    },
    "production": {
      "autoIncrement": true
    }
  },
  "submit": {
    "production": {
      "ios": {
        "appleId": "YOUR_APPLE_ID",
        "ascAppId": "YOUR_ASC_APP_ID",
        "appleTeamId": "YOUR_TEAM_ID"
      },
      "android": {
        "serviceAccountKeyPath": "./fastlane/google-play-key.json",
        "track": "internal"
      }
    }
  }
}
```

---

## Phase 3: iOS 証明書設定

EAS が証明書を自動管理する（推奨）:

```bash
eas credentials
```

または fastlane match を使う場合は `fastlane/Matchfile` を設定して:

```bash
export MATCH_PASSWORD="your-password"
bundle exec fastlane match appstore
```

---

## Phase 4: Android Keystore 設定

```bash
# EAS が自動生成（推奨）
eas credentials --platform android

# または既存の keystore をアップロード
eas credentials --platform android
# → "Set up a new keystore" → "Upload a keystore"
```

**重要**: keystore ファイルは絶対にリポジトリにコミットしない。EAS に保管するか、安全な場所に保存すること。

---

## Phase 5: Google Play API キー設定（Android）

1. [Google Play Console](https://play.google.com/console) → API アクセス → サービスアカウント作成
2. JSON キーファイルをダウンロード
3. `fastlane/google-play-key.json` として保存（`.gitignore` に追加）

---

## Phase 6: App Store Connect API キー設定（iOS）

1. [App Store Connect](https://appstoreconnect.apple.com) → ユーザーとアクセス → 統合 → App Store Connect API
2. キーを生成し `.p8` ファイルをダウンロード
3. `fastlane/AuthKey.p8` として保存（`.gitignore` に追加）

---

## Phase 7: ビルド & 配布

### TestFlight / Internal Testing へ配布

```bash
# iOS
eas build --platform ios --profile preview
eas submit --platform ios --latest

# Android
eas build --platform android --profile preview
eas submit --platform android --latest
```

### 本番ビルド

```bash
eas build --platform all --profile production
```

---

## Phase 8: OTA アップデート (EAS Update)

```bash
# インストール
npx expo install expo-updates

# アップデート配信（JS バンドルのみ、ストア審査不要）
eas update --branch main --message "Fix bug"
```

---

## GitHub Actions に必要な Secrets

| Secret 名 | 説明 |
|-----------|------|
| `EXPO_TOKEN` | EAS CLI 認証トークン（`eas whoami --token`）|
| `APP_STORE_CONNECT_API_KEY_ID` | App Store Connect API キー ID |
| `APP_STORE_CONNECT_API_ISSUER_ID` | Issuer ID |
| `APP_STORE_CONNECT_API_KEY_BASE64` | `.p8` ファイルの base64 |
| `GOOGLE_SERVICE_ACCOUNT_KEY` | Google Play サービスアカウント JSON の base64 |

```bash
# EXPO_TOKEN の取得
eas whoami --token

# .p8 を base64 エンコード
base64 -i fastlane/AuthKey.p8 | pbcopy

# google-play-key.json を base64 エンコード
base64 -i fastlane/google-play-key.json | pbcopy
```

---

## .gitignore に追加すべきファイル

```
# Expo
.expo/
dist/
web-build/

# EAS / Fastlane secrets
fastlane/AuthKey*.p8
fastlane/api_key.json
fastlane/google-play-key.json
*.keystore
*.jks

# 環境変数
.env
.env.local
.env.production
```

---

## トラブルシューティング

### EAS ビルドが失敗する

```bash
# ログ確認
eas build:view

# ローカルでビルドを試す
eas build --platform ios --profile preview --local
```

### Metro bundler のキャッシュをクリア

```bash
npx expo start --clear
```

### iOS シミュレータで起動しない

```bash
npx expo run:ios --device
```

### Android エミュレータで起動しない

```bash
npx expo run:android --device
```

---

## 参考リンク

- [EAS Build ドキュメント](https://docs.expo.dev/build/introduction/)
- [EAS Submit ドキュメント](https://docs.expo.dev/submit/introduction/)
- [EAS Update ドキュメント](https://docs.expo.dev/eas-update/introduction/)
- [Expo Router](https://docs.expo.dev/router/introduction/)
- [fastlane ドキュメント](https://docs.fastlane.tools/)
