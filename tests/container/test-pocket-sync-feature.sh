#!/usr/bin/env bash
set -euo pipefail
apt-get update
apt-get install -y --no-install-recommends bash ca-certificates sudo
useradd --create-home --shell /bin/bash docpunct-test
printf 'docpunct-test ALL=(ALL) NOPASSWD:ALL\n' >/etc/sudoers.d/docpunct-test
chmod 0440 /etc/sudoers.d/docpunct-test
sudo -u docpunct-test HOME=/home/docpunct-test bash -c '
  set -euo pipefail
  cd /workspace/docpunct
  export CARGO_BUILD_JOBS=2
  ./bin/docpunct install pocket-sync
  test -x "$HOME/.local/bin/pocket-sync"
  test -f "$HOME/.local/share/applications/pocket-sync.desktop"
  ldd "$HOME/.local/bin/pocket-sync" > /tmp/pocket-sync-ldd
  if grep -q "not found" /tmp/pocket-sync-ldd; then
    cat /tmp/pocket-sync-ldd
    exit 1
  fi
  mkdir -p "$HOME/.config/today.neil.pocket-sync"
  touch "$HOME/.config/today.neil.pocket-sync/preserve-test"
  ./bin/docpunct update pocket-sync
  ./bin/docpunct remove pocket-sync
  test ! -L "$HOME/.local/bin/pocket-sync"
  test ! -e "$HOME/.local/share/applications/pocket-sync.desktop"
  test -f "$HOME/.config/today.neil.pocket-sync/preserve-test"
  test -d "$HOME/.cache/docpunct/src/pocket-sync/.git"
'
