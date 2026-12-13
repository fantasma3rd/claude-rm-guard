# claude-rm-guard

Claude Codeが実行する`rm`をゴミ箱への移動に置き換えるBashツール用ガード

## 概要

AIエージェントは、対象物の削除に`rm`を用いるため、実行した時点でファイルが復元できなくなります。claude-rm-guardでは、2つの仕組みでこのリスクを下げます。

1. `rm` の置き換え: Claude CodeのBash内で実行される`rm`を、macOS標準の`trash`に置き換えます
2. 迂回コマンドのブロック: `/bin/rm`や`find -delete`などの、ゴミ箱を通らない削除コマンドを実行前に拒否します

## 前提条件

- macOS 15 以上
- Claude Code

## 構成

| ファイル | フック | 役割 |
| --- | --- | --- |
| `rm-guard/hooks/env.sh` | `SessionStart`、`CwdChanged` | `$CLAUDE_PROJECT_DIR/.claude/rm-guard/bin`を`PATH`に追加 |
| `rm-guard/bin/rm` | (`PATH`経由での呼び出し) | `rm`の引数解析、`/usr/bin/trash`へのリダイレクト |
| `rm-guard/hooks/guard.sh` | `PreToolUse` | Claude Codeが実行するコマンドの検査、ブロック |

## インストール

ガードを適用したいプロジェクトのルートで実行します。

1. `rm-guard/`を対象プロジェクトの`.claude/` 配下にコピー

2. `settings.local.json`の`hooks`を、対象プロジェクトの`.claude/settings.local.json`に追加

3. Claude Codeを再起動

```txt
<your-project>/
└── .claude/
    ├── settings.local.json
    └── rm-guard/
        ├── bin/rm
        └── hooks/
            ├── env.sh
            └── guard.sh
```

## 使い方

Claude CodeがBashで`rm`を実行すると、自動でゴミ箱に移動します。

また、ゴミ箱を迂回するコマンドは、次のメッセージでブロックされます。

```log
[rm-guard] This command bypasses the trash. Use 'rm <path>' or 'trash <path>' to safely delete files. If required, ask the user to execute it.
```

## 制限

- ガードの対象は、Claude CodeのBashツールから実行されるコマンドのみであり、ユーザー自身のターミナルには影響しません
- 検知は正規表現によるもので、すべての削除手段を防げるわけではありません

## ライセンス

[GNU GPL v3](./LICENSE)
