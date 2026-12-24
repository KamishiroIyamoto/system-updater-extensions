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

Install ShellCheck:

```bash
sudo apt update
sudo apt install shellcheck
```

Run the linter:

```bash
shellcheck install.sh update-*
```

---

## Adding a new extension to this repository

1. Fork this repository.
2. Create `update-<name>` at the repository root.
3. Make sure it follows the plugin contract in [README.md](../README.md).
4. Add a row to the **Available extensions** table in `README.md`.
5. Open a pull request.

You do **not** need to edit `install.sh`.

`install.sh` discovers `update-*` files automatically through the GitHub
trees API. The only place where the extension is described to users is the
**Available extensions** table in `README.md`.

---

## Rules

- Use `#!/bin/bash` or `#!/usr/bin/env bash`.
- Use `set -euo pipefail`.
- Set a unique `UI_NAME`.
- Add `# shellcheck disable=SC2034` above `UI_NAME="..."`. ShellCheck does
  not follow `source`, so it cannot see that `UI_NAME` is used inside
  `update-ui.sh`.
- Use the shared UI library.
- Do not call `exit` inside the update function.
- Do not set a custom `trap EXIT`; use `_script_cleanup()` instead.
- Prefer `✅` for success, `❌` for failure, `⚠️` for warnings.
- Keep output user-friendly.
- Write detailed logs to the log file, not to the terminal.

### Minimal content

```bash
#!/bin/bash
set -euo pipefail

# shellcheck disable=SC2034
UI_NAME="myapp"
source "$HOME/.local/lib/update-ui.sh"

_update_myapp() {
    echo "Updating myapp..."
    # Your update logic goes here.
}

header "MyApp update"
ensure_sudo
step_fn "🚀 MyApp: check and update" _update_myapp || true
footer
```

### Shared UI functions

| Function | Purpose |
|---|---|
| `header "Title"` | Print the top banner |
| `step "Label" cmd args...` | Run a command as a step |
| `step_fn "Label" fn_name` | Run a function as a step |
| `footer` | Print the bottom banner |
| `ensure_sudo` | Prompt for sudo once and keep it alive |
| `info "message"` | Print an info line |
| `warn "message"` | Print a warning |

### Cleanup

If your plugin creates temporary files:

```bash
TMP_DIR="$(mktemp -d)"

_script_cleanup() {
    rm -rf "$TMP_DIR"
}
```

The library calls `_script_cleanup` automatically on exit.

### Avoiding package-manager conflicts

`u` runs plugins after APT, Flatpak, and Snap updates. Plugins can therefore safely use those package managers.

Two plugins can still conflict with each other if both call `apt` or `flatpak` simultaneously. If that happens:

```bash
UPDATE_JOBS=1 u
```

or:

```bash
UPDATE_SKIP_PLUGINS="one two" u
```

### Naming

Use a clear name:

```text
update-ayugram
update-rscode
update-myapp
```

`u` displays the name without the `update-` prefix.

### Testing

```bash
~/.local/bin/update-myapp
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
- test `install.sh <name>`
- test `update-<name>` directly
- update the **Available extensions** table in `README.md`

---

## Commit messages

```text
feat: add update-myapp
fix: handle missing flatpak
docs: update README
```