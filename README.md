# dotfiles

[chezmoi](https://www.chezmoi.io/) で管理している macOS 用の設定。

## セットアップ

```sh
xcode-select --install
# 1Password アプリを入れてサインインし、「CLI と連携」「SSH エージェント」を有効にしておく
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply harasou
```

`init --apply` で次が順に走る。

1. Homebrew が無ければインストール
2. 設定ファイルを配置
3. `brew bundle`（`~/.config/homebrew/Brewfile`）
4. `mise install`（`~/.config/mise/config.toml`）
5. ログインシェルを Homebrew の bash に変更
6. iTerm2 の設定フォルダを `~/.config/iterm2` に向ける

## 日常の操作

| やりたいこと | コマンド |
|---|---|
| 設定を編集して反映 | `chezmoi edit --apply <file>` |
| アプリ側で変えた設定を取り込む | `chezmoi re-add` |
| 差分を見る | `chezmoi diff` |
| リポジトリの更新を反映 | `chezmoi update` |

## 拡張ポイント

このリポジトリに入れないマシン固有・非公開の設定は、次の場所に置くと読み込まれる。

| 対象 | 場所 |
|---|---|
| bash | `~/.bash.d/*.sh` |
| ssh | `~/.ssh/config.d/*` |
| git | `~/.config/git/config.local` |
| mise | `~/.config/mise/conf.d/*.toml` |
