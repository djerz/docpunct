# Pocket Sync

```sh
./bin/docpunct install pocket-sync
./bin/docpunct update pocket-sync
./bin/docpunct remove pocket-sync
```

This opt-in feature builds the latest stable GitHub release of
[Pocket Sync](https://github.com/neil-morrison44/pocket-sync) on Ubuntu.
It uses docpunct's Node and Rust features and installs the GTK/WebKitGTK 4.1
development packages with sudo. Builds use `npm ci` and locked Cargo
dependencies, and can require substantial time, memory, and disk space.
If an existing toolchain is too old for the current upstream release, run
`./bin/docpunct update node rust` before retrying.

Launch `pocket-sync` or choose **Pocket Sync** in the application menu.
The Pocket's SD card must first be initialized by the Pocket; connect it and
select its root folder in the app. No device or SD-card files are changed by
the docpunct installer.

Sources and build caches live in `~/.cache/docpunct/src/pocket-sync`.
The binary, icon, and installed release tag live under
`~/.local/share/docpunct/pocket-sync`; the command is linked into
`~/.local/bin`. Updates rebuild the latest stable release and refuse dirty
source checkouts. Use docpunct to update this source-built installation.

Removal preserves application settings, saves, backups, SD-card files,
the source checkout, Node, Rust, and shared system packages. Unrelated commands
and desktop entries are preserved. This feature is not selected by `desktop-apps`.

Run the real build/update/remove lifecycle in a disposable Ubuntu container with
`./bin/docpunct test-pocket-sync-feature 26.04` (the default; also accepts 24.04).
