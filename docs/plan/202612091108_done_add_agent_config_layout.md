# 共用 docs の配置と install スクリプトの追加

## 目的

AI コーディングエージェント用の共用 docs（instructions と skills）をこのリポジトリに置き、
各プロジェクトへ install できるようにする。

## 方針

- プロジェクトや環境に依存する値は `{key}` の形の placeholder で書く
- placeholder は install 時に置換せず、エージェントの入口ファイルに対応表（Project facts）として載せる
- 値はプロジェクト側の `.agent-config.yaml` に置き、コミットする
- 入口ファイル（`AGENTS.md`、`CLAUDE.md`、`copilot-instructions.md`）は手で書かず、install が生成する

## 手順

1. [x] `instructions/`、`skills/`、`agents/`、`templates/` の雛形を置く
2. [x] `install/install.sh` を作る（設定の読み込み、入口ファイルの生成、skills の配置、placeholder の検査）
3. [x] `install/install.ps1` を同じ仕様で作る
4. [x] `Readme.md`、`docs/ARCHITECTURE.md`、`docs/TODO.md` を更新する
5. [x] 一時ディレクトリで `install.sh` を動かして確認する
