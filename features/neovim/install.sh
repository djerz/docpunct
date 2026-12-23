#!/usr/bin/env bash
set -euo pipefail

repo="$DOCPUNCT_SRC_DIR/neovim"
mkdir -p "$DOCPUNCT_SRC_DIR" "$HOME/.local"

if [[ ! -d "$repo/.git" ]]; then
  git clone https://github.com/neovim/neovim.git "$repo"
fi

tag="$(curl -fsSL https://api.github.com/repos/neovim/neovim/releases/latest |
  jq -er 'select(.draft == false and .prerelease == false) | .tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))')"
git -C "$repo" fetch origin "refs/tags/$tag:refs/tags/$tag"
git -C "$repo" checkout "$tag"
make -C "$repo" CMAKE_BUILD_TYPE=RelWithDebInfo CMAKE_INSTALL_PREFIX="$HOME/.local"
make -C "$repo" install

