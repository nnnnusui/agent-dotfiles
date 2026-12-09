# CLAUDE.md

このリポジトリの指示は GitHub Copilot 用のファイルにまとめている。Claude Code もこれらに従う。

@.github/copilot-instructions.md

## Copilot 用の他の指示ファイル

以下のファイルがある場合は、Copilot と同じ条件で読んで従う。

- `.github/instructions/*.instructions.md`: フロントマターの `applyTo` のグロブが作業対象のファイルに一致するとき
- `.github/prompts/*.prompt.md`: ユーザーがプロンプト名を指定したとき

## このプロジェクトでの上書き

`.github/copilot-instructions.md` と食い違う場合は、以下を優先する。

- 文書（`Readme.md`、`docs/` 以下、skills の本文など）は日本語で書く。内容を検討するための文書であるため
- コミットメッセージは英語のまま。`Created with AI` 行は `Created with AI (<モデル名>) in Claude Code` とする
