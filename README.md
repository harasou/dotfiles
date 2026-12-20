# dotfiles

[chezmoi](https://www.chezmoi.io/) で管理している macOS 用の設定。

## 新しい Mac のセットアップ

### 1. Command Line Tools を入れる

git とコンパイラが入る（Homebrew もこれを前提にしている）。ダイアログが出るので完了まで待つ。

```sh
xcode-select --install
```

### 2. App Store にサインインする

Brewfile の `mas` 行（Xcode など）は App Store にサインインしていないと入らない。

### 3. dotfiles を適用する

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply harasou
```

次が順に走る。途中で sudo のパスワードと Enter を何度か求められる。

1. Homebrew が無ければインストール（`run_once_before_00-homebrew.sh`）
2. 設定ファイルを配置
3. `brew bundle`（`~/.config/homebrew/Brewfile`）。1Password・Rex などのアプリもここで入る
4. `mise install`（`~/.config/mise/config.toml`）
5. ログインシェルを Homebrew の bash に変更（`/etc/shells` への追記と `chsh`）

アプリを手で先に入れておくと、`brew bundle` が「既にある」で止まるので入れない。
途中で失敗したら、原因を直して `chezmoi apply` を再実行する（済んだ処理は飛ばされる）。

### 4. 1Password を設定する

端末ごとに必要。設定は同期されない。

1. サインインする（既存の端末の「別のデバイスを設定」で QR コードを出すと Secret Key の手入力が要らない）
2. 設定 → 開発者 で次を有効にする
   - 「1Password CLI と連携する」
   - 「SSHエージェント」の「SSHエージェントの設定」から有効化（バージョンによりボタンの場所・文言が変わる）

SSH は 1Password の SSH エージェント経由で認証する（`~/.ssh/config` の `IdentityAgent`）。

### 5. ターミナルを開き直す

Rex を起動する（設定は `~/.config/rex/init.lua`）。ログインシェル（Homebrew の bash）が反映された状態で開く。

```sh
echo $BASH_VERSION   # 5.x になっていること
```

### 6. アプリの初回設定

| アプリ | やること |
|---|---|
| Rex | 起動して初期設定 |
| Karabiner-Elements | 起動して、入力監視・ドライバ拡張を許可 |
| Hammerspoon | 起動して、アクセシビリティを許可。ログイン時に起動を有効化 |
| Alfred | 起動して、アクセシビリティを許可。Spotlight のショートカットと入れ替え |
| Docker Desktop | 起動して初期設定 |
| Google Drive | サインイン |
| gh | `gh auth login` |
| gcloud | `gcloud auth login` |

### 7. 動作確認

```sh
chezmoi doctor
chezmoi diff            # 差分が無いこと
ssh -T git@github.com   # 1Password の承認が出て、認証されること
mise ls                 # ランタイムが入っていること
```

## 日常の操作

| やりたいこと | コマンド |
|---|---|
| 設定を編集して反映 | `chezmoi edit --apply <file>` |
| アプリ側で変えた設定を取り込む | `chezmoi re-add` |
| 差分を見る | `chezmoi diff` |
| リポジトリの更新を反映 | `chezmoi update` |
| アプリを追加 | Brewfile を編集して `chezmoi apply`（変更時だけ `brew bundle` が走る） |

## 拡張ポイント

このリポジトリに入れないマシン固有・非公開の設定は、次の場所に置くと読み込まれる。

| 対象 | 場所 |
|---|---|
| bash | `~/.bash.d/*.sh` |
| ssh | `~/.ssh/config.d/*` |
| git | `~/.config/git/config.local` |
| mise | `~/.config/mise/conf.d/*.toml` |
| ディレクトリごとの環境変数 | そのディレクトリの `mise.toml` / `mise.local.toml` の `[env]`（direnv は使わない）。初回は `mise trust <ファイル>` が要る。`mise.local.toml` は git の全体 ignore に入っている |
| Homebrew | `~/.config/homebrew/` に別の Brewfile を置き、`brew bundle --file` で入れる |
