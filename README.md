# dotfiles

macOS設定を再現可能にしたリポジトリです（公開前提でセキュリティ優先）。

## 使い方

```zsh
./install.sh --with-brew   # 新Mac初期化（--dry-run / --skip-defaults 可）
./export.sh                # 現在のMacから再エクスポート
```

既存ファイルは `~/dotfiles-backup-<日時>/` へ退避されます。defaults適用後は再ログイン推奨。

## 含まれるもの

- シェル設定、Neovim、VS Code/Cursor/Windsurf/Zed等のエディタ設定
- エージェント指示: `AGENTS.md`、`CLAUDE.md`、`.codex/AGENTS.md`
- macOS defaults（XML plist。ByHost版 `currentHost.NSGlobalDomain` を含む）
- `Brewfile`（JetBrainsMono Nerd Fontのcaskを含む）

## セキュリティ

秘密は `tools/redact.py` で自動マスクします（`TINYFISH_API_KEY`、opencodeのAPIキー、code-serverのパスワード、gitconfigのメール）。

入れないもの: `gh/hosts.yml`、SSH鍵、`credentials`類、`browse` / `.claude` のsettings、`.codex/config.toml`、各種 `mcp.json`、cmuxのdefaults本体。

復元時に手動で入れるもの: gitメール、各種APIキー、`gh auth login`、SSH鍵。

## 注意

- cmuxの `~/.config/cmux/cmux.json` はテンプレート中心です。ファイル管理にするには設定のコメントを外してください。
- 壁紙を自動変更するLaunchAgent（`com.tinsel-alpha.wallpaper`）は無効化済みで、`install.sh` はインストールしません。
- TCC許可・キーチェーン・Touch IDは復元できないため、新しいMacでGUI設定してください。
