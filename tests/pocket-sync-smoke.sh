#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmpdir="$(mktemp -d)"
trap 'rm -rf -- "$tmpdir"' EXIT
export HOME="$tmpdir/home" PATH="$tmpdir/bin:$PATH"
export NVM_DIR="$HOME/.nvm" DOCPUNCT_SRC_DIR="$tmpdir/src"
export DOCPUNCT_FEATURE_DIR="$repo_root/features/pocket-sync"
export POCKET_TEST_LOG="$tmpdir/calls"
mkdir -p "$tmpdir/bin" "$HOME/.cargo" "$NVM_DIR"
cat >"$HOME/.cargo/env" <<'MOCK'
export POCKET_CARGO_LOADED=1
MOCK
cat >"$NVM_DIR/nvm.sh" <<'MOCK'
nvm() { test "$*" = 'use --silent default'; export POCKET_NODE_LOADED=1; }
MOCK
cat >"$tmpdir/bin/curl" <<'MOCK'
#!/usr/bin/env bash
printf '{"tag_name":"%s","draft":false,"prerelease":false}\n' "${POCKET_TEST_TAG:-v99.1.0}"
MOCK
cat >"$tmpdir/bin/sudo" <<'MOCK'
#!/usr/bin/env bash
printf 'sudo %s\n' "$*" >>"$POCKET_TEST_LOG"
MOCK
cat >"$tmpdir/bin/git" <<'MOCK'
#!/usr/bin/env bash
set -eu
printf 'git %s\n' "$*" >>"$POCKET_TEST_LOG"
if [[ "$1" = clone ]]; then
  mkdir -p "$3/.git" "$3/src-tauri/icons"
  printf icon >"$3/src-tauri/icons/128x128.png"
else
  case "$3" in
    remote) printf 'https://github.com/neil-morrison44/pocket-sync.git\n' ;;
    status) printf '%s' "${POCKET_TEST_DIRTY:-}" ;;
  esac
fi
MOCK
cat >"$tmpdir/bin/npm" <<'MOCK'
#!/usr/bin/env bash
set -eu
[[ "$POCKET_CARGO_LOADED" = 1 && "$POCKET_NODE_LOADED" = 1 ]]
printf 'npm %s\n' "$*" >>"$POCKET_TEST_LOG"
if [[ "$1" = run ]]; then
  [[ "$*" = 'run tauri -- build --ci --no-bundle -- --locked' ]]
  [[ "$CARGO_TARGET_DIR" = "$PWD/src-tauri/target" ]]
  [[ -z "${CARGO_BUILD_TARGET:-}" ]]
  [[ "${POCKET_TEST_BUILD_FAIL:-0}" = 0 ]] || exit 1
  mkdir -p src-tauri/target/release
  printf '#!/bin/sh\nprintf "Pocket Sync fixture\\n"\n' >src-tauri/target/release/pocket-sync
fi
MOCK
chmod +x "$tmpdir/bin/"*
"$DOCPUNCT_FEATURE_DIR/install.sh" >/dev/null
[[ "$("$HOME/.local/bin/pocket-sync")" = 'Pocket Sync fixture' ]]
grep -Fxq 'v99.1.0' "$HOME/.local/share/docpunct/pocket-sync/version"
grep -Fxq 'npm ci --include=dev' "$POCKET_TEST_LOG"
grep -Fq 'libwebkit2gtk-4.1-dev' "$POCKET_TEST_LOG"
POCKET_TEST_TAG=v99.2.0 "$DOCPUNCT_FEATURE_DIR/update.sh" >/dev/null
grep -Fxq 'v99.2.0' "$HOME/.local/share/docpunct/pocket-sync/version"
for scenario in dirty invalid build; do
  case "$scenario" in
    dirty) export POCKET_TEST_DIRTY=' M package.json' ;;
    invalid) export POCKET_TEST_TAG='v99.3.0-beta' ;;
    build) export POCKET_TEST_BUILD_FAIL=1 ;;
  esac
  if "$DOCPUNCT_FEATURE_DIR/update.sh" >/dev/null 2>&1; then
    printf 'expected %s update to fail\n' "$scenario" >&2; exit 1
  fi
  unset POCKET_TEST_DIRTY POCKET_TEST_TAG POCKET_TEST_BUILD_FAIL
  grep -Fxq 'v99.2.0' "$HOME/.local/share/docpunct/pocket-sync/version"
  [[ -x "$HOME/.local/bin/pocket-sync" ]]
done
mkdir -p "$HOME/.config/today.neil.pocket-sync"
touch "$HOME/.config/today.neil.pocket-sync/settings"
"$DOCPUNCT_FEATURE_DIR/remove.sh" >/dev/null
"$DOCPUNCT_FEATURE_DIR/remove.sh" >/dev/null
[[ ! -e "$HOME/.local/bin/pocket-sync" && ! -L "$HOME/.local/bin/pocket-sync" ]]
[[ ! -e "$HOME/.local/share/applications/pocket-sync.desktop" ]]
[[ -f "$HOME/.config/today.neil.pocket-sync/settings" && -d "$DOCPUNCT_SRC_DIR/pocket-sync/.git" ]]
printf foreign >"$HOME/.local/bin/pocket-sync"
printf foreign >"$HOME/.local/share/applications/pocket-sync.desktop"
if "$DOCPUNCT_FEATURE_DIR/install.sh" >/dev/null 2>&1; then
  printf 'expected foreign command refusal\n' >&2; exit 1
fi
"$DOCPUNCT_FEATURE_DIR/remove.sh" >/dev/null
[[ "$(cat "$HOME/.local/bin/pocket-sync")" = foreign ]]
[[ "$(cat "$HOME/.local/share/applications/pocket-sync.desktop")" = foreign ]]
printf 'pocket-sync smoke tests passed\n'
