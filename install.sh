#!/bin/zsh
# スクリプトを ~/.local/bin に入れ、1つ目のプロファイルを作る
#   ./install.sh <プロファイル名> [--name "アプリ名"] [--color 色] [--letter 文字]
#   例: ./install.sh Account2 --name "Claude 2" --color blue --letter 2
set -e
here="${0:A:h}"

[[ "$(uname)" == Darwin ]] || { echo "macOS 専用です"; exit 1; }

mkdir -p "$HOME/.local/bin" "$HOME/.local/share/claude-profiles"
install -m 755 "$here/bin/claude-profile" "$here/bin/claude-profile-build" "$HOME/.local/bin/"
install -m 644 "$here/share/makeicon.swift" "$HOME/.local/share/claude-profiles/"
echo "スクリプトを ~/.local/bin に入れました"

if [[ -n "$1" ]]; then
  "$HOME/.local/bin/claude-profile-build" "$@"
fi

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo ""
  echo "⚠ ~/.local/bin が PATH に入っていません。ターミナルで使うには、次を ~/.zshrc に足してください:"
  echo '   export PATH="$HOME/.local/bin:$PATH"'
fi
