# dotfiles — macOS設定のコード管理

このMacの設定を、新しいMacへ再現できる形で固めたリポジトリです。
リモートは公開リポジトリ（`sigma7863/dotfiles`）なので、セキュリティを最優先にしています。

- シェル／開発ツール設定 … `dotfiles/`（`install.sh` が `$HOME` へsymlink）
- macOS純正設定 … `defaults/*.plist`（XML plist。`defaults export/import` で読み書き）
- アプリ一覧 … `Brewfile`（`brew bundle dump` で生成）

## 使い方

### 新しいMacで初期化

```zsh
./install.sh --with-brew   # Brewfileも入れる場合（フォントcask含む）
./install.sh --dry-run     # 何をするか表示だけする
./install.sh --skip-defaults
```

既存ファイルは削除されず、`~/dotfiles-backup-<日時>/` へ退避されます。

### 今のMacから再エクスポート

```zsh
./export.sh
git status --short   # 中身を確認してからcommit
```

 `defaults/defaults-read.txt` は人間が読むためのスナップショットです
（適用用ではありません。適用はplist側）。ローカルパスを含むため `.gitignore` 済みで、公開しません。

## セキュリティポリシー（公開リポジトリ前提）

`export.sh` はallowlistに含めたファイルだけをコピーし、秘密らしき値を
自動で伏せます（`tools/redact.py`）。

- `.zshrc` の `TINYFISH_API_KEY`、`opencode` の `X-API-Key`、code-serverの `password` は
  `REDACTED_SET_LOCALLY` に置換済みです。実値はこのリポジトリに入っていません。
- `.gitconfig` のメールアドレスは `you@example.com` のプレースホルダーです。
  新しいMacでは `git config --global user.email` で自分のものを設定してください。
- シェル設定ファイル内の `/Users/<user>` は `$HOME` に、`.gitconfig` 内は `~` に置換してあります（移植性のため）。
- `.config/gh/hosts.yml`（認証トークンを含む）はコピー対象外です。新しいMacで `gh auth login` してください。
- `.ssh/config` は含みますが、秘密鍵（`id_*`）と `known_hosts` は**含みません**。
- `.config/private-secrets/`、`*credentials*` などは `.gitignore` でも除外しています。

### 意図的に入れていないもの

- `.config/browse/settings.json`、`.claude/settings.json`
  （絶対パスや状態情報が多く、公開リポジトリには不向きなため）
- `.codex/config.toml`、`.cursor/mcp.json`（`sc_token` のリテラルを含み、マスキングの完全性が未検証のため）
- `Library/Application Support/Code/User/mcp.json`（複数の秘密キーを含むため）
- `com.cmuxterm.app` のdefaults（ウィンドウ位置などの状態が中心で再現性が低いため）
- `com.mitchellh.ghostty` / `com.googlecode.iterm2`（アプリ自体が入っておらず、残ったテンプレートのみのため）
- ディレクトリごと巨大なもの（`~/.codex`、`~/.claude`、`~/.cargo`、`~/.rustup`、各AIツールのキャッシュ等）

## エージェント指示ファイル

グローバルなエージェント指示はdotfilesで管理するのが定石です
（例: 公開dotfilesでも `~/.codex/AGENTS.md` や `agents/AGENTS.md` を置くリポジトリがあります）。

このリポジトリでは次を `$HOME` へsymlinkします。

- `AGENTS.md` / `CLAUDE.md`（ホーム直下）
- `.codex/AGENTS.md`（Codexのグローバル指示）

いずれもトークン形状の文字列やメールアドレスを含まないことを確認済みです。
プロジェクト固有の `AGENTS.md`（各リポジトリ直下のもの）は対象外です。

## ターミナルとエディタについて

- ターミナルは **cmux**（`/Applications/cmux.app`、libghosttyベース）を使っています。
  - `~/.config/cmux/cmux.json` はJSONCテンプレートで、現在は設定の大半がコメントアウトです。
    設定をファイル管理にするには、cmuxのSettingsで必要な項目をこのファイル側に書き出してください（コメントを外す）。
  - `~/Library/Application Support/com.mitchellh.ghostty/config` は初期テンプレートのみなので対象外にしました。
- エディタは **Neovim**（LazyVim、`~/.config/nvim/`）で、すでに収録済みです。
  `~/.vimrc` が無いのもそのためです（Vim 9.2も別に入っていますが設定ファイルはありません）。
- フォントは `~/Library/Fonts` のJetBrainsMono Nerd Fontを、`Brewfile` の
  `font-jetbrains-mono-nerd-font` caskで再現します。

## 壁紙の自動変更について

以前、壁紙が6時間ごとに変わっていた原因はmacOS標準のShuffleではなく、
LaunchAgent `com.tinsel-alpha.wallpaper` が
`~/tinsel-alpha/portrait/auto_wallpaper.py` を定期実行していたためでした。

このジョブは停止済みで、plistは
`~/Library/LaunchAgents/com.tinsel-alpha.wallpaper.plist.disabled`
（参考コピー：`launchagents-disabled/`）に無効化されています。
`install.sh` はこれをインストールしません。

再有効化したい場合だけ：

```zsh
mv ~/Library/LaunchAgents/com.tinsel-alpha.wallpaper.plist.disabled \
   ~/Library/LaunchAgents/com.tinsel-alpha.wallpaper.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.tinsel-alpha.wallpaper.plist
```

## 対象の `defaults` ドメイン

`NSGlobalDomain`、`com.apple.dock`、`com.apple.finder`、
`com.apple.screensaver`、`com.apple.screencapture`、`com.apple.controlcenter`、
`com.apple.loginwindow`、`com.apple.WindowManager`、`com.apple.universalaccess`、
`com.apple.SoftwareUpdate`、`com.apple.wallpaper`、
`com.apple.AppleMultitouchTrackpad`、
`com.apple.driver.AppleBluetoothMultitouch.trackpad`、
`com.apple.symbolichotkeys`、`com.apple.Terminal`、`dev.zed.Zed`

加えてByHost版の `currentHost.NSGlobalDomain`（キーボード修飾キー付け替え、
トラックパッドのジェスチャ等。通常のNSGlobalDomainには含まれません）を
`defaults/currentHost.NSGlobalDomain.plist` として収録し、
`apply-defaults.sh` が `-currentHost` でimportします。

## コード化できないもの

- TCC許可（カメラ／マイク／フルディスクアクセス等）
- キーチェーン、Touch ID
- 壁紙の内部データ
  （`~/Library/Application Support/com.apple.wallpaper/Store/Index.plist`）

これらは新しいMacでGUIから設定し直します。`defaults import` 後は
再ログインすると全設定が確実に反映されます。
