# docs_skills

AI コーディングエージェント用の共用 docs（instructions と skills）を検討し、各プロジェクトへ配る。

検討をしやすくするため、文書は日本語で書く。

## 構成

- `instructions/`: すべてのエージェントの入口ファイルに載せる共通の指示
- `skills/`: エージェントが必要なときに読み込む skills（`<name>/SKILL.md`）
- `agents/`: エージェントごとの設定（`agent.conf` に入口ファイルと skills の配置先、`header.md` に先頭に載せる文）
- `templates/agent-config.yaml`: プロジェクト側に置く設定の雛形
- `install/`: プロジェクトへ配る install スクリプト

## プロジェクトへの install

1. `templates/agent-config.yaml` をプロジェクトのルートに `.agent-config.yaml` としてコピーし、値を埋める
2. install を実行する

   ```sh
   install/install.sh path/to/project
   ```

   Windows では `pwsh install/install.ps1 path/to/project` を使う
3. 生成された入口ファイル、skills、`.agent-config.yaml` をプロジェクトでコミットする

値を変えたときや、このリポジトリの docs を更新したときは install をやり直す。

## placeholder

プロジェクトや環境に依存する値は、本文に `{formatter_command}` のような placeholder で書く。
install は placeholder を置換せず、入口ファイルの Project facts の表に値を載せる。エージェントはその表で読み替える。

## このリポジトリ自身の指示ファイル

- `.github/copilot-instructions.md`: GitHub Copilot 用のメタガイドライン
- `CLAUDE.md`: Claude Code 用の入口。Copilot 用の指示ファイルを読み込み、このプロジェクト固有の上書き（文書を日本語で書くことなど）を加える
