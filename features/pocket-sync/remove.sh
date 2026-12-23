#!/usr/bin/env bash
set -euo pipefail

install_dir="$HOME/.local/share/docpunct/pocket-sync"
command_path="$HOME/.local/bin/pocket-sync"
desktop_file="$HOME/.local/share/applications/pocket-sync.desktop"
if [[ -L "$command_path" && "$(readlink "$command_path")" == "$install_dir/pocket-sync" ]]; then
  rm -- "$command_path"
fi
if [[ -f "$desktop_file" && ! -L "$desktop_file" ]] &&
  grep -Fqx '# Managed by docpunct pocket-sync feature.' "$desktop_file"; then
  rm -- "$desktop_file"
fi
if [[ ! -L "$install_dir" && -f "$install_dir/.docpunct-owned" ]]; then
  rm -f -- "$install_dir/pocket-sync" "$install_dir/icon.png" "$install_dir/version" "$install_dir/.docpunct-owned"
  rmdir -- "$install_dir" 2>/dev/null || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$(dirname "$desktop_file")" >/dev/null 2>&1 || true
fi
printf 'Keeping Pocket Sync user configuration, Pocket files, source checkout, and shared build packages.\n'
