#!/bin/bash
# iTerm2 の設定を ~/.config/iterm2 から読み書きさせる
set -eu
defaults write com.googlecode.iterm2 PrefsCustomFolder -string "$HOME/.config/iterm2"
defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
