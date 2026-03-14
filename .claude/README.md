# Agent Teams Setup (Project Local)

## 追加ファイル

- `.claude/settings.json`
- `CLAUDE.md`
- `.claude/skills/team-research/SKILL.md`
- `.claude/skills/team-impl/SKILL.md`
- `.claude/skills/team-review/SKILL.md`
- `.claude/skills/codex.md`

## 前提

1. `tmux` をインストール
2. Claude Code をこのプロジェクトで起動

## 運用ポリシー

- リサーチ/設計は Claude で進める
- 設計確定前に Codex へ相談して方針を決定する
- 実装とテストは Codex に任せる（Claude では実装しない）

## 実行例

```text
/team-research アプリの調査と設計
/team-impl 機能の Codex 実装ハンドオフ作成
/team-review main
/codex このプロジェクトのコードをレビューして
```
