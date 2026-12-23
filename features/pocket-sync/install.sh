#!/usr/bin/env bash
set -euo pipefail

repo="$DOCPUNCT_SRC_DIR/pocket-sync"
install_dir="$HOME/.local/share/docpunct/pocket-sync"
command_path="$HOME/.local/bin/pocket-sync"
desktop_file="$HOME/.local/share/applications/pocket-sync.desktop"
marker='# Managed by docpunct pocket-sync feature.'

# Check ownership before building or changing any installed files.
for path in "$command_path" "$desktop_file"; do
  if [[ -e "$path" || -L "$path" ]]; then
    if [[ "$path" == "$command_path" && -L "$path" && "$(readlink "$path")" == "$install_dir/pocket-sync" ]]; then
      continue
    fi
    if [[ -L "$path" ]] || ! grep -Fqx "$marker" "$path"; then
      printf 'refusing to replace foreign Pocket Sync file: %s\n' "$path" >&2
      exit 1
    fi
  fi
done
if [[ -e "$install_dir" || -L "$install_dir" ]]; then
  if [[ -L "$install_dir" || ! -f "$install_dir/.docpunct-owned" ]]; then
    printf 'refusing to replace foreign Pocket Sync directory: %s\n' "$install_dir" >&2
    exit 1
  fi
fi

if [[ -s "$HOME/.cargo/env" ]]; then
  # shellcheck source=/dev/null
  . "$HOME/.cargo/env"
fi
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
# shellcheck source=/dev/null
. "$NVM_DIR/nvm.sh"
nvm use --silent default

tag="$(curl -fsSL https://api.github.com/repos/neil-morrison44/pocket-sync/releases/latest |
  jq -er 'select(.draft == false and .prerelease == false) | .tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))')"

sudo apt-get update
sudo apt-get install -y build-essential pkg-config libgtk-3-dev libwebkit2gtk-4.1-dev \
  libxdo-dev libssl-dev libayatana-appindicator3-dev librsvg2-dev patchelf

mkdir -p "$DOCPUNCT_SRC_DIR"
if [[ ! -e "$repo" ]]; then
  git clone https://github.com/neil-morrison44/pocket-sync.git "$repo"
fi
[[ -d "$repo/.git" ]] || { printf 'not a Pocket Sync Git checkout: %s\n' "$repo" >&2; exit 1; }
[[ "$(git -C "$repo" remote get-url origin)" == https://github.com/neil-morrison44/pocket-sync.git ]] || {
  printf 'unexpected Pocket Sync source origin\n' >&2; exit 1;
}
[[ -z "$(git -C "$repo" status --porcelain)" ]] || {
  printf 'Pocket Sync source checkout has local changes; leaving it untouched\n' >&2; exit 1;
}
git -C "$repo" fetch origin "refs/tags/$tag:refs/tags/$tag"
git -C "$repo" checkout --detach "$tag"
(
  cd "$repo"
  npm ci --include=dev
  # Tauri runs the frontend build first. No installer bundles or signing keys needed.
  # Override external Cargo output settings so the installed artifact is predictable.
  unset CARGO_BUILD_TARGET
  export CARGO_TARGET_DIR="$repo/src-tauri/target"
  npm run tauri -- build --ci --no-bundle -- --locked
)

mkdir -p "$install_dir" "$HOME/.local/bin" "$(dirname "$desktop_file")"
touch "$install_dir/.docpunct-owned"
install -m 0755 "$repo/src-tauri/target/release/pocket-sync" "$install_dir/pocket-sync"
install -m 0644 "$repo/src-tauri/icons/128x128.png" "$install_dir/icon.png"
printf '%s\n' "$tag" >"$install_dir/version"
ln -sfn "$install_dir/pocket-sync" "$command_path"
cat >"$desktop_file" <<EOF
[Desktop Entry]
$marker
Type=Application
Name=Pocket Sync
Comment=Manage an Analogue Pocket
Exec="$command_path"
Icon=$install_dir/icon.png
Terminal=false
Categories=Utility;Game;
EOF
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$(dirname "$desktop_file")" >/dev/null 2>&1 || true
fi
printf 'Pocket Sync %s installed. See features/pocket-sync/HOWTO.md.\n' "$tag"
