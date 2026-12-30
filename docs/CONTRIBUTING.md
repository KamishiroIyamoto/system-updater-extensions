# Contributing

Thank you for considering a contribution.

This file is for adding an extension **to this repository**, so it becomes
available to everyone who uses the installer.

If you only want a private `update-*` script on your own machine, you do not
need this file - see the **Adding your own extension** section in
[README.md](../README.md). Local scripts are discovered by `u` automatically.

---

## Ways to contribute

- Add a new extension
- Improve an existing extension
- Improve documentation

---

## Development setup

```bash
git clone https://github.com/KamishiroIyamoto/system-updater-extensions.git
cd system-updater-extensions
```

Install ShellCheck using your distribution's package manager
(for example, `sudo apt install shellcheck`, `sudo dnf install ShellCheck`,
or `sudo pacman -S shellcheck`).

Run the linter:

```bash
shellcheck install.sh update-*
```

---

## Naming

Every extension file must be named:

```text
update-{package}-{method}
```

Rules:

- `{package}` is lowercase, no spaces, no dots.
- `{method}` is lowercase, no spaces, no dots.
- Both parts are required.
- The separator is a single hyphen.

Common methods:

| Method | Meaning |
|---|---|
| `flatpak` | Flatpak application |
| `snap` | Snap package |
| `deb` | Debian package installed via `apt` |
| `rpm` | RPM package |
| `appimage` | AppImage binary |
| `archive` | Any archive |
| `self` | Application has its own updater |
| `script` | Official install script |

If you are unsure of the method, pick the one that most closely matches how
the package was installed on the user's machine.

### Multiple methods for the same package

You can add several extensions for the same `{package}` with different
`{method}` suffixes. For example:

```text
update-opencode-archive
update-opencode-deb
update-opencode-appimage
```

Each extension is independent and installed separately. Users pick the one
that matches their installation.

Do not try to auto-detect the method inside one plugin. Use separate files.
`u` shows every installed method in its output, and users can skip any
unwanted method with `UPDATE_SKIP_PLUGINS`.

---

## Adding a new extension to this repository

1. Fork this repository.
2. Create `update-{package}-{method}` at the repository root.
3. Make sure it follows the plugin contract in [README.md](../README.md).
4. Add a row to the **Available extensions** table in `README.md`.
5. Open a pull request.

You do **not** need to edit `install.sh`. `install.sh` discovers
`update-*` files automatically through the GitHub trees API. The only
place where the extension is described to users is the **Available
extensions** table in `README.md`.

---

## Rules

- Use `#!/bin/bash` or `#!/usr/bin/env bash`.
- Use `set -euo pipefail`.
- Use `update-{package}-{method}` naming.
- Set a unique `UI_NAME` to the full `<package>-<method>` string.
  For example, `UI_NAME="ayugram-flatpak"`.
- Add `# shellcheck disable=SC2034` above `UI_NAME="..."`. ShellCheck does
  not follow `source`, so it cannot see that `UI_NAME` is used inside
  `update-ui.sh`.
- Use the shared UI library.
- Do not call `exit` inside the update function.
- Do not set a custom `trap EXIT`; use `_script_cleanup()` instead.
- Do not call `sudo` directly; use `as_root`, and request sudo with
  `ensure_sudo || return 1` only when privileged work is actually needed.
- Parse GitHub API responses with `github_api_get`, `github_release_tag`,
  and `github_release_asset_url`; avoid GNU-only `grep -P` and fragile
  JSON line assumptions.
- Use `version_ge` for archive versions and `deb_version_ge`,
  `deb_package_version`, `install_deb_package` for `.deb` extensions.
- Use `install_binary_atomic` when replacing binaries that may be running.
- Prefer `✅` for success, `❌` for failure, `⚠️` for warnings.
- Do not use `✓`, `✗`, `◆`, `⚠`, `⏳`.
- Call `report_updates "..."` only when the package was actually updated.
- Keep output user-friendly.
- Write detailed logs to the log file, not to the terminal.

---

## Testing

Test the installer:

```bash
bash install.sh --list
bash install.sh <full-name>
bash install.sh <package>
```

Test the extension directly:

```bash
~/.local/bin/update-<package>-<method>
```

Test through the main updater:

```bash
u
```

Check logs:

```text
~/.local/state/system-update/
```

---

## Pull requests

Before opening a pull request:

- run ShellCheck on `install.sh` and every `update-*`
- test `install.sh --list`
- test `install.sh <full-name>`
- test `install.sh <package>`
- test `update-<package>-<method>` directly
- update the **Available extensions** table in `README.md`

---

## Commit messages

```text
feat: add update-myapp-archive
fix: handle missing flatpak
docs: update README
```