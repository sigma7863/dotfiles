#!/usr/bin/env bash
# Import every plist in defaults/ back into the defaults system.
# Usage: ./apply-defaults.sh [--dry-run]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

shopt -s nullglob
plists=("$REPO_DIR"/defaults/*.plist)
if [ "${#plists[@]}" -eq 0 ]; then
  echo "no plists in defaults/ (run ./export.sh first)"
  exit 0
fi

for plist in "${plists[@]}"; do
  domain="$(basename "$plist" .plist)"
  # Special case: ByHost (per-machine) global domain.
  if [ "$domain" = "currentHost.NSGlobalDomain" ]; then
    if [ "$DRY_RUN" = 1 ]; then
      echo "[dry-run] defaults -currentHost import -globalDomain $plist"
    else
      defaults -currentHost import -globalDomain "$plist"
      echo "imported: currentHost NSGlobalDomain"
    fi
    continue
  fi
  if [ "$DRY_RUN" = 1 ]; then
    echo "[dry-run] defaults import $domain $plist"
  else
    defaults import "$domain" "$plist"
    echo "imported: $domain"
  fi
done

if [ "$DRY_RUN" = 1 ]; then
  echo "[dry-run] killall Dock Finder"
else
  killall Dock >/dev/null 2>&1 || true
  killall Finder >/dev/null 2>&1 || true
fi
echo "defaults applied. Log out and back in for all settings to take effect."
