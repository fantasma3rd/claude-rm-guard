#!/bin/bash
# env.sh --- PATHの自動設定

# Claude用環境ファイルの存在確認
if [ -z "$CLAUDE_ENV_FILE" ]; then
  exit 0
fi

# プロジェクトルートディレクトリの存在確認
if [ -z "$CLAUDE_PROJECT_DIR" ]; then
  exit 0
fi

DIR="$CLAUDE_PROJECT_DIR/.claude/rm-guard/bin"

# 環境ファイルへの追記
cat >> "$CLAUDE_ENV_FILE" <<EOF

case ":\$PATH:" in
  *":$DIR:"*)
    ;;
  *)
    export PATH="$DIR:\$PATH"
    ;;
esac

EOF

exit 0