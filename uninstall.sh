#!/bin/zsh
# 作ったアプリとスクリプトを取り除く（ログイン情報などのデータは残す）
#   ./uninstall.sh            … 全部のプロファイルのアプリとスクリプトを削除
#   ./uninstall.sh <名前>     … そのプロファイルのアプリだけ削除
SHARE="$HOME/.local/share/claude-profiles"
LSREG=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

remove_profile() {
  local conf="$SHARE/$1.conf" app_name=""
  [[ -f "$conf" ]] || { echo "プロファイル「$1」はありません"; return; }
  source "$conf"
  local app="$HOME/Applications/$app_name.app"
  if [[ -d "$app" ]]; then
    "$LSREG" -u "$app" 2>/dev/null
    if [[ -d "$HOME/.Trash" ]]; then
      mv "$app" "$HOME/.Trash/$app_name $(date +%Y%m%d-%H%M%S).app" && echo "ゴミ箱へ: $app"
    else
      rm -rf "$app" && echo "削除: $app"
    fi
  fi
  rm -f "$conf"
  echo "  データは残しています: $HOME/Library/Application Support/Claude-$1"
}

if [[ -n "$1" ]]; then
  remove_profile "$1"
else
  for conf in "$SHARE"/*.conf(N); do remove_profile "${conf:t:r}"; done
  rm -f "$HOME/.local/bin/claude-profile" "$HOME/.local/bin/claude-profile-build"
  rm -rf "$SHARE"
  echo "スクリプトを削除しました"
fi
echo "Dock に登録していた場合は、Dock から外してください。"
