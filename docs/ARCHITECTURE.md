# アーキテクチャ

## 全体の流れ

```text
docs_skills                          プロジェクト
├── instructions/*.md  ─┐
├── agents/<agent>/     ├─ install ─→ 入口ファイル（AGENTS.md など）の生成ブロック
│   header.md          ─┘             └─ Project facts の表 ← .agent-config.yaml の facts
└── skills/<name>/     ─── install ─→ <agent の skills_dir>/<name>/
```

## 設計の判断

### placeholder は置換せず、対応表で解決する

共用 docs の `{key}` は install 時に置換せず、入口ファイルの Project facts の表に値を載せる。

- 入口ファイルは毎回 context に入るため、必要なときだけ読み込まれる skills の placeholder もこの表で解決できる
- 配った docs がプロジェクト間で同じ内容になり、更新の反映と差分の確認が楽になる
- 値がないことを「なし」などと書けば、エージェントが文脈に合わせて判断できる

hooks や settings.json のように機械が読むファイルでは対応表を使えない。そのため、将来はそうしたファイルに限って install 時に置換する。書式は `{key}` のまま使える。

### 入口ファイルは生成する

`AGENTS.md`、`CLAUDE.md`、`copilot-instructions.md` は、ファイルを読み込む仕組みの有無がエージェントごとに違う。
そこで、3 つとも `instructions/` を結合して生成する。生成した内容はマーカー（`<!-- agent-config:begin -->` から `<!-- agent-config:end -->` まで）で囲む。
install をやり直したときはマーカーの間だけを書き換え、その外にあるプロジェクト固有の記述は残す。

### 値はプロジェクト側の設定ファイルに置く

値は CLI 引数ではなく、プロジェクトでコミットする `.agent-config.yaml` に置く。これで install をやり直しても同じ結果になる。
bash と PowerShell の両方で外部ツールなしに読めるよう、書式は YAML の狭い範囲（インライン形式のリストと、1 段の mapping）に限る。

### placeholder の検査

install は何かを書き込む前に、使われているすべての `{key}` に値があるかを調べ、値がなければ失敗する。
コードブロックの中は、言語の構文として `{}` を使うことがある。そのため、コードブロックの中で値がないときは警告だけにする。
