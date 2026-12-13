#!/bin/bash

# Toolによる実行コマンドの切り出し
cmd=$(jq -r '.tool_input.command // empty')
if [ -z "$cmd" ]; then
  exit 0
fi

# ガードパターン設定
S='[[:space:]]'
START="(^|[;&|(\`]|$S)"
patterns=(
  "${START}(/usr/bin/|/bin/)(rm|unlink)($S|\$)"
  "${START}\\\\rm($S|\$)"
  "${START}command$S+(-p$S+)?rm($S|\$)"
  "${START}(unlink|shred)$S"
  "${START}find$S.*-delete"
  "${START}rsync$S.*--delete"
  "${START}git$S+clean"
)

# ガード検知処理
for pat in "${patterns[@]}"; do
  if printf '%s' "$cmd" | grep -Eq -- "$pat"; then
    echo "[rm-guard] This command bypasses the trash. Use 'rm <path>' or 'trash <path>' to safely delete files. If required, ask the user to execute it." >&2
    exit 2
  fi
done
exit 0