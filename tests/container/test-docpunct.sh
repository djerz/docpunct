#!/usr/bin/env bash
set -euo pipefail

apt-get update
apt-get install -y --no-install-recommends \
  bash \
  ca-certificates \
  git \
  python3 \
  shellcheck \
  sudo \
  zstd
rm -rf /var/lib/apt/lists/*

useradd --create-home --shell /bin/bash docpunct-test
printf 'docpunct-test ALL=(ALL) NOPASSWD:ALL\n' >/etc/sudoers.d/docpunct-test
chmod 0440 /etc/sudoers.d/docpunct-test

sudo -u docpunct-test \
  HOME=/home/docpunct-test \
  DOCPUNCT_CACHE_DIR=/home/docpunct-test/.cache/docpunct \
  bash -lc '
    set -euo pipefail
    cd /workspace/docpunct
    bash -n bin/docpunct features/*/*.sh features/epel/epel features/epel/msmtp-wrapper
    shellcheck bin/docpunct features/*/*.sh features/epel/epel features/epel/msmtp-wrapper
    ./tests/smoke.sh
    ./bin/docpunct install python-uv
    export PATH="$HOME/.local/bin:$PATH"
    command -v uv
    command -v uvx
    test -f "$DOCPUNCT_CACHE_DIR/state/python-uv/owned-by-docpunct"
    uv --version
    ./bin/docpunct update python-uv
    mkdir -p "$HOME/.local/share/uv/tools"
    touch "$HOME/.local/share/uv/tools/preserved"
    ./bin/docpunct remove python-uv
    hash -r
    ! command -v uv
    ! command -v uvx
    test ! -e "$HOME/.local/bin/uv"
    test ! -e "$HOME/.local/bin/uvx"
    test -f "$HOME/.local/share/uv/tools/preserved"
    ./bin/docpunct install debian-cli-packages
    dpkg-query -W -f="\${Status}\n" libicu-dev | grep -qx "install ok installed"
    dpkg-query -W -f="\${Status}\n" git-crypt | grep -qx "install ok installed"
    test -x /usr/bin/fdfind
    test -L "$HOME/.local/bin/fd"
    test "$(readlink "$HOME/.local/bin/fd")" = "/usr/bin/fdfind"
    ./bin/docpunct update debian-cli-packages
    ./bin/docpunct install github-cli
    gh --version
    test -f /etc/apt/keyrings/githubcli-archive-keyring.gpg
    test -f /etc/apt/sources.list.d/github-cli.sources
    test ! -e /etc/apt/sources.list.d/github-cli.list
    ./bin/docpunct update github-cli
    mkdir -p "$HOME/.config/gh"
    touch "$HOME/.config/gh/hosts.yml"
    ./bin/docpunct remove github-cli
    test ! -e /etc/apt/keyrings/githubcli-archive-keyring.gpg
    test ! -e /etc/apt/sources.list.d/github-cli.sources
    test ! -e /etc/apt/sources.list.d/github-cli.list
    test -f "$HOME/.config/gh/hosts.yml"
    ./bin/docpunct install gpg
    for package in gnupg pass pinentry-curses; do
      dpkg-query -W -f="\${Status}\n" "$package" | grep -qx "install ok installed"
    done
    gpg --batch --passphrase "" --quick-generate-key \
      "docpunct container test <docpunct@example.invalid>" default default never
    gpg_fingerprint="$(gpg --batch --with-colons --list-secret-keys \
      "docpunct@example.invalid" | awk -F: '\''$1 == "fpr" { print $10; exit }'\'')"
    pass init "$gpg_fingerprint"
    git config --global credential.helper store
    ./bin/docpunct install gcm-gpg
    mapfile -t credential_helpers < <(
      git config --global --includes --get-all credential.helper
    )
    test "${#credential_helpers[@]}" -eq 3
    test "${credential_helpers[0]}" = store
    test -z "${credential_helpers[1]}"
    test "${credential_helpers[2]}" = /usr/local/bin/git-credential-manager
    grep -F "credentialStore = gpg" \
      "$HOME/.config/docpunct/git-credential-manager.gitconfig"
    DOCPUNCT_FEATURE_DIR="$PWD/features/gcm-keyring" \
      ./features/gcm-keyring/configure.sh
    grep -F "credentialStore = secretservice" \
      "$HOME/.config/docpunct/git-credential-manager.gitconfig"
    DOCPUNCT_FEATURE_DIR="$PWD/features/gcm-gpg" \
      ./features/gcm-gpg/configure.sh
    grep -F "credentialStore = gpg" \
      "$HOME/.config/docpunct/git-credential-manager.gitconfig"
    dpkg-query -W -f="\${Status}\n" util-linux-extra | grep -qx "install ok installed"
    apt-cache show libfuse2t64 >/dev/null
    ./bin/docpunct install debian-mail-packages
    for package in isync notmuch libnotmuch-dev msmtp rsync libsecret-tools util-linux w3m; do
      dpkg-query -W -f="\${Status}\n" "$package" | grep -qx "install ok installed"
    done
    dpkg-query -L libnotmuch-dev | grep -Eq "/libnotmuch\.so$"
    ./bin/docpunct update debian-mail-packages
  '
