#!/usr/bin/env bash
# Capture the current Mac's settings into this repo.
# Safe by default: secrets are redacted (tools/redact.py) and
# machine-local credential files are never copied.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO_DIR"

copy_redacted() {
  local src="$HOME/$1" dst="$REPO_DIR/dotfiles/$1"
  if [ -f "$src" ]; then
    mkdir -p "$(dirname "$dst")"
    python3 "$REPO_DIR/tools/redact.py" "$src" "$dst"
    echo "dotfiles: $1"
  else
    echo "skip (missing): $1"
  fi
}

echo "== dotfiles (allowlist only) =="
copy_redacted ".zshrc"
copy_redacted ".bashrc"
copy_redacted ".profile"
copy_redacted ".zprofile"
copy_redacted ".zshenv"
copy_redacted ".gitignore_global"
copy_redacted ".npmrc"
copy_redacted ".gitconfig"
copy_redacted ".hammerspoon/init.lua"
# SSH host config only. Private keys / known_hosts are NEVER copied.
copy_redacted ".ssh/config"
# Agent instruction files (global): AGENTS.md / CLAUDE.md conventions.
copy_redacted "AGENTS.md"
copy_redacted "CLAUDE.md"
copy_redacted ".codex/AGENTS.md"
copy_redacted ".config/git/ignore"
# NOTE: .config/gh/hosts.yml is intentionally excluded (holds auth tokens).
# Run `gh auth login` on the new Mac instead.
copy_redacted ".config/gh/config.yml"
copy_redacted ".config/gh-dash/config.yml"
copy_redacted ".config/cmux/cmux.json"
copy_redacted ".config/amp/settings.json"
copy_redacted ".config/herdr/config.toml"
copy_redacted ".config/manicode/settings.json"
copy_redacted ".config/rstudio/rstudio-prefs.json"
# Single config files whose secret-looking values are redacted by redact.py:
copy_redacted ".config/opencode/opencode.json"
copy_redacted ".config/code-server/config.yaml"
copy_redacted ".config/zed/settings.json"
# Editor settings (Library paths keep the same relative layout via install.sh):
copy_redacted "Library/Application Support/Code/User/settings.json"
copy_redacted "Library/Application Support/Cursor/User/settings.json"
copy_redacted "Library/Application Support/Cursor/User/keybindings.json"
copy_redacted "Library/Application Support/Windsurf/User/settings.json"
# Deliberately EXCLUDED (see README.md "Security policy"):
#   .config/browse/settings.json, .claude/settings.json (absolute-path/state heavy)
#   .codex/config.toml, .cursor/mcp.json (sc_token literals, masking unverified)
#   Library/Application Support/Code/User/mcp.json (multiple secret keys)

# Shell files: /Users/<user> -> $HOME (portable; expands in shell).
# .gitconfig: -> ~ instead (git expands ~/ but not $HOME).
for rel in ".zshrc" ".bashrc" ".profile" ".zprofile" ".zshenv"; do
  f="$REPO_DIR/dotfiles/$rel"
  [ -f "$f" ] && sed -i '' "s|$HOME|\$HOME|g" "$f"
done
if [ -f "$REPO_DIR/dotfiles/.gitconfig" ]; then
  sed -i '' "s|$HOME|~|g" "$REPO_DIR/dotfiles/.gitconfig"
fi
for f in "$HOME"/.config/fish/conf.d/*.fish; do
  [ -e "$f" ] || continue
  copy_redacted ".config/fish/conf.d/$(basename "$f")"
done
# nvim tree, excluding .DS_Store
if [ -d "$HOME/.config/nvim" ]; then
  while IFS= read -r -d '' src; do
    rel=".config/nvim/${src#"$HOME/.config/nvim/"}"
    case "$rel" in */.DS_Store) continue ;; esac
    copy_redacted "$rel"
  done < <(find "$HOME/.config/nvim" -type f -print0)
fi

echo "== macOS defaults (XML plists) =="
mkdir -p "$REPO_DIR/defaults"
DOMAINS=(
  NSGlobalDomain
  com.apple.dock
  com.apple.finder
  com.apple.screensaver
  com.apple.screencapture
  com.apple.controlcenter
  com.apple.loginwindow
  com.apple.WindowManager
  com.apple.universalaccess
  com.apple.SoftwareUpdate
  com.apple.wallpaper
  com.apple.AppleMultitouchTrackpad
  com.apple.driver.AppleBluetoothMultitouch.trackpad
  com.apple.symbolichotkeys
  com.apple.Terminal
  dev.zed.Zed
)
: > "$REPO_DIR/defaults/defaults-read.txt"
for domain in "${DOMAINS[@]}"; do
  if defaults read "$domain" >/dev/null 2>&1; then
    defaults export "$domain" - > "$REPO_DIR/defaults/$domain.plist"
    echo "defaults: $domain"
    {
      echo "===== $domain ====="
      defaults read "$domain" 2>/dev/null || true
      echo
    } >> "$REPO_DIR/defaults/defaults-read.txt"
  else
    echo "skip (no such domain): $domain"
  fi
done
# ByHost global domain: keyboard modifier mapping, trackpad gestures, etc.
# This is NOT covered by the regular NSGlobalDomain export above.
if defaults -currentHost export -globalDomain - > "$REPO_DIR/defaults/currentHost.NSGlobalDomain.plist" 2>/dev/null; then
  echo "defaults(currentHost): NSGlobalDomain"
  {
    echo "===== currentHost NSGlobalDomain ====="
    defaults -currentHost read -globalDomain 2>/dev/null || true
    echo
  } >> "$REPO_DIR/defaults/defaults-read.txt"
else
  echo "skip (no currentHost global domain)"
fi

echo "== Homebrew Brewfile =="
if command -v brew >/dev/null 2>&1; then
  # --no-vscode: avoid probing editorextension CLIs (cursor/code), which can fail.
  HOMEBREW_NO_AUTO_UPDATE=1 brew bundle dump --force --no-vscode --file="$REPO_DIR/Brewfile" \
    || echo "WARNING: brew bundle dump failed; keeping any previous Brewfile"
  echo "Brewfile written"
  # Locally installed ~/Library/Fonts JetBrainsMono Nerd Font -> reproducible as a cask.
  if [ -f "$REPO_DIR/Brewfile" ] && ! grep -q "font-jetbrains-mono-nerd-font" "$REPO_DIR/Brewfile"; then
    printf '\n# Nerd Font used locally (~/Library/Fonts)\ncask "font-jetbrains-mono-nerd-font"\n' >> "$REPO_DIR/Brewfile"
    echo "Brewfile: added font-jetbrains-mono-nerd-font cask"
  fi
else
  echo "brew not found, skipping Brewfile"
fi

echo "== disabled LaunchAgents (reference only, install.sh does not install) =="
mkdir -p "$REPO_DIR/launchagents-disabled"
for f in "$HOME"/Library/LaunchAgents/com.tinsel-alpha.wallpaper.plist.disabled; do
  [ -e "$f" ] || continue
  cp "$f" "$REPO_DIR/launchagents-disabled/"
  echo "copied: $(basename "$f")"
done

echo "== leak scan (key names / token shapes only, values are not printed) =="
python3 - "$REPO_DIR" <<'PY'
import pathlib, re, sys
repo = pathlib.Path(sys.argv[1])
pat = re.compile(r"(ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9_\-]{16,}|AKIA[0-9A-Z]{16})")
hits = []
for p in repo.rglob("*"):
    if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts and p.stat().st_size < 2_000_000:
        try:
            t = p.read_text(errors="ignore")
        except Exception:
            continue
        if pat.search(t):
            hits.append(str(p.relative_to(repo)))
if hits:
    print("WARNING possible secrets in:", ", ".join(hits))
    sys.exit(1)
print("OK: no token-shaped strings found")
PY

echo "export done. Review with: git -C \"$REPO_DIR\" status --short"
