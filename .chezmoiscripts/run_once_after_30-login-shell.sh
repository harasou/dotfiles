#!/bin/bash
# ログインシェルを Homebrew の bash にする（sudo のパスワードを聞かれる）
set -eu
BASH_PATH=/opt/homebrew/bin/bash
[ -x "$BASH_PATH" ] || { echo "skip: $BASH_PATH が無い"; exit 0; }
grep -qx "$BASH_PATH" /etc/shells || echo "$BASH_PATH" | sudo tee -a /etc/shells >/dev/null
if [ "$(dscl . -read ~ UserShell | awk '{print $2}')" != "$BASH_PATH" ]; then
  chsh -s "$BASH_PATH"
fi
