docpunct := "./bin/docpunct"

bootstrap:
    {{docpunct}} bootstrap

install feature:
    {{docpunct}} install {{feature}}

update feature:
    {{docpunct}} update {{feature}}

remove feature:
    {{docpunct}} remove {{feature}}

list:
    {{docpunct}} list

status:
    {{docpunct}} status

shellcheck:
    {{docpunct}} shellcheck

test-smoke:
    {{docpunct}} test-smoke

test-container ubuntu="26.04":
    {{docpunct}} test-container {{ubuntu}}

test-containers:
    {{docpunct}} test-containers

test-claude-code-cli-feature ubuntu="26.04":
    {{docpunct}} test-claude-code-cli-feature {{ubuntu}}

test-docker-feature ubuntu="26.04":
    {{docpunct}} test-docker-feature {{ubuntu}}

test-devcontainer-cli-feature ubuntu="26.04":
    {{docpunct}} test-devcontainer-cli-feature {{ubuntu}}

test-doublecmd-feature ubuntu="26.04":
    {{docpunct}} test-doublecmd-feature {{ubuntu}}

test-google-earth-pro-feature ubuntu="26.04":
    {{docpunct}} test-google-earth-pro-feature {{ubuntu}}

test-github-copilot-cli-feature ubuntu="26.04":
    {{docpunct}} test-github-copilot-cli-feature {{ubuntu}}

test-mistral-vibe-feature ubuntu="26.04":
    {{docpunct}} test-mistral-vibe-feature {{ubuntu}}

test-openai-codex-cli-feature ubuntu="26.04":
    {{docpunct}} test-openai-codex-cli-feature {{ubuntu}}

test-ollama-feature ubuntu="26.04":
    {{docpunct}} test-ollama-feature {{ubuntu}}

test-obsidian-feature ubuntu="26.04":
    {{docpunct}} test-obsidian-feature {{ubuntu}}

test-retroarch-feature ubuntu="26.04":
    {{docpunct}} test-retroarch-feature {{ubuntu}}

test-zero-ad-feature ubuntu="26.04":
    {{docpunct}} test-zero-ad-feature {{ubuntu}}

test-neovide-feature ubuntu="26.04":
    {{docpunct}} test-neovide-feature {{ubuntu}}

test-pocket-sync-feature ubuntu="26.04":
    {{docpunct}} test-pocket-sync-feature {{ubuntu}}

test:
    {{docpunct}} test

relink:
    {{docpunct}} relink
