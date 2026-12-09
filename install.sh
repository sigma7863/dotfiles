#!/usr/bin/env bash
# Set up a fresh Mac from this repo.
#   ./install.sh [--with-brew] [--skip-defaults] [--dry-run]
# Dotfiles are symlinked file-by-file into $HOME. Any pre-existing
# file that is not already a symlink to this repo is moved to
# ~/dotfiles-backup-<timestamp>/ first (nothing is deleted).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
WITH_BREW=0
SKIP_DEFAULTS=0
DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --with-brew) WITH_BREW=1 ;;
    --skip-defaults) SKIP_DEFAULTS=1 ;;
    --dry-run) DRY_RUN=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

run() {
  if [ "$DRY_RUN" = 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

BACKUP_DIR="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
echo "== dotfiles =="
while IFS= read -r -d '' src; do
  rel="${src#"$REPO_DIR/dotfiles/"}"
  dest="$HOME/$rel"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok (already linked): $rel"
    continue
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    run mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    run mv "$dest" "$BACKUP_DIR/$rel"
    echo "backup: $rel -> $BACKUP_DIR/$rel"
  fi
  run mkdir -p "$(dirname "$dest")"
  run ln -s "$src" "$dest"
  echo "link: $rel"
done < <(find "$REPO_DIR/dotfiles" -type f -print0 | sort -z)

if [ "$WITH_BREW" = 1 ]; then
  echo "== Homebrew (Brewfile) =="
  if [ "$DRY_RUN" = 1 ]; then
    echo "[dry-run] brew bundle --file=$REPO_DIR/Brewfile"
  else
    brew bundle --file="$REPO_DIR/Brewfile"
  fi
fi

if [ "$SKIP_DEFAULTS" = 0 ]; then
  echo "== macOS defaults =="
  if [ "$DRY_RUN" = 1 ]; then
    "$REPO_DIR/apply-defaults.sh" --dry-run
  else
    "$REPO_DIR/apply-defaults.sh"
  fi
fi

cat <<'EOF'

Done. Remaining manual steps:
  1. Redacted secrets: set real values locally, e.g.
       export TINYFISH_API_KEY="..."   (in ~/.zshrc.local or your secrets manager)
     The repo copy contains only REDACTED_SET_LOCALLY.
     Also: .gitconfig email is a placeholder (you@example.com) in this
     public repo — set your own with `git config --global user.email ...`.
     Redacted: opencode X-API-Key, code-server password.
  2. GitHub CLI: run `gh auth login` (hosts.yml with tokens is not in this repo).
     SSH: copy your own private keys manually (~/.ssh/config is included,
     id_* keys and known_hosts are not).
  3. TCC permissions (camera/mic/full-disk access), keychain and Touch ID
     cannot be restored from dotfiles; approve them in System Settings.
  4. Log out and back in so imported defaults fully apply.
  5. The auto-wallpaper LaunchAgent (com.tinsel-alpha.wallpaper) stays
     DISABLED: install.sh deliberately does not install
     launchagents-disabled/*.plist.disabled. See README.md to re-enable.
EOF
