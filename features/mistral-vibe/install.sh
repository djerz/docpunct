#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"
# Resolve the application release explicitly: an unconstrained uv install can
# silently backtrack to an older Vibe when newer dependencies cannot resolve.
version="$(curl -fsSL https://pypi.org/pypi/mistral-vibe/json |
  jq -er '.info.version | select(test("^[0-9]+(\\.[0-9]+)*(\\.post[0-9]+)?$"))')"
# Stable Vibe explicitly requires beta-versioned OpenTelemetry packages.
# Constrain Vibe itself to stable while accepting its upstream dependencies.
uv tool install --python 3.12 --upgrade --prerelease allow "mistral-vibe==$version"
