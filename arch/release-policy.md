# Feature release policy audit

Audited install and update paths for every feature. Latest means the current
stable channel of the existing source, not a change of package source.

| Features | Selection policy |
| --- | --- |
| brave-browser, visual-studio-code, google-chrome, github-cli, docker | Newest candidate from configured vendor stable APT repositories. |
| debian-cli-packages, debian-gui-packages, debian-mail-packages, fd-find, gpg, printer-hp-m175nw | Newest configured Ubuntu APT candidates; upstream versions may be newer. |
| retroarch | Stable PPA candidates except libretro-mupen64plus-next (N64) and libretro-fbneo (Neo Geo), intentionally from the restricted testing/nightly PPA. |
| google-earth-pro | Official current stable Debian download. |
| doublecmd, obsidian, github-copilot-cli, gcm-gpg, gcm-keyring, ollama, nerdfonts | GitHub latest published non-prerelease release; existing asset/checksum verification retained. |
| neovim, pocket-sync | Latest published stable GitHub release; validated version tag; source build with upstream dependencies retained. |
| node | Latest stable NVM release and latest released Node Current (not LTS). |
| rust | Rustup stable toolchain; update no longer refreshes beta/nightly toolchains. |
| neovide | Cargo registry latest non-prerelease release; --locked retains upstream dependency lockfile. |
| python-uv | Official unversioned installer or uv self update selects stable release. |
| mistral-vibe | Resolve current stable Vibe from PyPI metadata, then require that exact version with Python 3.12 and --prerelease allow for upstream dependencies; no silent app-version backtracking. |
| claude-code-cli, devcontainer-cli, openai-codex-cli | Publisher-maintained npm latest distribution tag; explicit @latest on install/update. |
| zero-ad | Current release linked by the official Linux download page; validated version and checksum. Explicit test/version overrides retained. |
| core, desktop-apps | Meta-features; no independent upstream version. |
| dotfiles, epel | Repository-owned configuration/scripts; Neovim plugin lockfile remains separate. |
| debug-corpo-proxy | Diagnostics only; probes current GCM release without installing it. |

Install skips already marked features; use `update FEATURE` to refresh them.
Dependencies are not automatically updated. Publisher npm tags and configured
APT priorities remain authoritative; this audit does not promise a newer
upstream version than those channels provide. No host upgrade is performed.

Official references: [Cargo install](https://doc.rust-lang.org/cargo/commands/cargo-install.html),
[npm install](https://docs.npmjs.com/cli/v11/commands/npm-install/),
[uv resolution](https://docs.astral.sh/uv/concepts/resolution/),
[Rust release channels](https://doc.rust-lang.org/book/appendix-07-nightly-rust.html).

Verification: full host ShellCheck and smoke suite passed, including mocked
Neovim release selection, invalid/prerelease metadata, download failure, and
Rust stable-only updates. Live GitHub latest-release metadata checks passed
for all nine release repositories. Neovim was not rebuilt in this audit.

Vibe diagnosis: the unconstrained resolver selected 2.2.1 when prerelease
policy excluded dependencies required by current stable 3.2.8. The older
release then failed against MCP's newer API. Explicitly selecting stable
3.2.8 and allowing its upstream dependencies passed the CLI startup check.
Python 3.12 avoids the Python 3.15 native-extension build incompatibility.
The selector now discovers the stable version dynamically rather than pinning
3.2.8 in the recipe. No MCP dependency override is needed.

The full Ubuntu 26.04 Vibe install/startup/update/startup/remove lifecycle
passed with 3.2.8, preserving user configuration and uv.
