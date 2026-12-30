# system-updater-extensions

[![ShellCheck](https://img.shields.io/github/actions/workflow/status/KamishiroIyamoto/system-updater-extensions/shellcheck.yml?label=ShellCheck&logo=github&logoColor=white)](https://github.com/KamishiroIyamoto/system-updater-extensions/actions/workflows/shellcheck.yml)

A collection of application-specific updater plugins for
[system-updater](https://github.com/KamishiroIyamoto/system-updater).

The main updater `u` automatically discovers every executable file matching:

```text
~/.local/bin/update-*
```

So once you install an extension from this repository, `u` runs it automatically.

---

## Requirements

- [system-updater](https://github.com/KamishiroIyamoto/system-updater)

---

## Available extensions

| Extension | Updates | Requires |
|---|---|---|
| `update-opencode-deb` | [OpenCode](https://github.com/anomalyco/opencode) | `apt`, `dpkg`, `curl` |
| `update-opencode-archive` | [OpenCode](https://github.com/anomalyco/opencode) | `curl` |
| `update-hiddify-deb` | [Hiddify app](https://github.com/hiddify/hiddify-app) | `apt`, `dpkg`, `curl` |
| `update-kubo-archive` | [Kubo](https://github.com/ipfs/kubo) | `curl`, `tar` |
| `update-ipfs-desktop-deb` | [IPFS Desktop](https://github.com/ipfs/ipfs-desktop) | `apt`, `dpkg`, `curl` |
| `update-rscode-deb` | [RSCode](https://github.com/rokartur/rscode) | `apt`, `dpkg`, `curl` |
| `update-ayugram-flatpak` | [AyuGram Desktop](https://github.com/AyuGram/AyuGramDesktop) | `flatpak`, `curl` |
| `update-happ-desktop-deb` | [Happ Desktop](https://github.com/Happ-proxy/happ-desktop) | `apt`, `dpkg`, `curl` |
| `update-mtproxy-checker-gui-deb` | [MTProxy Checker GUI](https://github.com/KamishiroIyamoto/mtproxy-checker-gui) | `apt`, `dpkg`, `curl` |
| `update-mtproxy-checker-deb` | [MTProxy Checker CLI](https://github.com/KamishiroIyamoto/mtproxy-checker) | `apt`, `dpkg`, `curl` |
| `update-kafkalet-archive` | [kafkalet](https://github.com/sneiko/kafkalet) | `curl`, `tar` |

---

## Installation

### Install all extensions

```bash
curl -fsSL \
  https://raw.githubusercontent.com/KamishiroIyamoto/system-updater-extensions/main/install.sh \
  -o /tmp/install-extensions.sh
bash /tmp/install-extensions.sh
```

### Install specific extensions

```bash
bash /tmp/install-extensions.sh ayugram-flatpak rscode-deb
```

### Install every method for one package

The installer also accepts just the package name. It installs every
`<package>-*` extension it finds:

```bash
bash /tmp/install-extensions.sh ayugram
```

### List available extensions

```bash
bash /tmp/install-extensions.sh --list
```

### Manual install

```bash
git clone https://github.com/KamishiroIyamoto/system-updater-extensions.git
cd system-updater-extensions
bash install.sh
```

### Install one extension manually

```bash
curl -fsSL \
  https://raw.githubusercontent.com/KamishiroIyamoto/system-updater-extensions/main/update-ayugram-flatpak \
  -o ~/.local/bin/update-ayugram-flatpak
chmod +x ~/.local/bin/update-ayugram-flatpak
```

---

## Usage

### Update everything

```bash
u
```

### Update one extension directly

```bash
update-{package}-{method}    # for example: update-ayugram-flatpak
```

### Skip an extension during `u`

You can skip by full name, or by package prefix:

```bash
UPDATE_SKIP_PLUGINS="rscode-deb" u       # skip one method
UPDATE_SKIP_PLUGINS="rscode"     u       # skip every rscode-* extension
```

### Run extensions sequentially

```bash
UPDATE_JOBS=1 u
```

---

## Updating extensions

Re-run the installer to refresh installed extensions:

```bash
curl -fsSL \
  https://raw.githubusercontent.com/KamishiroIyamoto/system-updater-extensions/main/install.sh \
  -o /tmp/install-extensions.sh
bash /tmp/install-extensions.sh
```

Or install a single updated extension:

```bash
curl -fsSL \
  https://raw.githubusercontent.com/KamishiroIyamoto/system-updater-extensions/main/update-ayugram-flatpak \
  -o ~/.local/bin/update-ayugram-flatpak
chmod +x ~/.local/bin/update-ayugram-flatpak
```

---

## Uninstall

Remove one extension:

```bash
rm -f ~/.local/bin/update-ayugram-flatpak
```

Remove all extensions:

```bash
rm -f ~/.local/bin/update-*
```

---

## Adding your own extension

Place an executable script named `update-{package}-{method}` in
`~/.local/bin/`. `u` discovers it automatically. A minimal complete example:

```bash
#!/bin/bash
set -euo pipefail

# shellcheck disable=SC2034
UI_NAME="myapp-archive"
# shellcheck source=/dev/null
source "$HOME/.local/lib/update-ui.sh"

REPO="owner/myapp"
API_URL="https://api.github.com/repos/${REPO}/releases/latest"
TMP_DIR="$(mktemp -d)"

_script_cleanup() {
    rm -rf "$TMP_DIR"
}

_update_myapp() {
    local release_json latest_version asset_name asset_url current

    release_json="$(github_api_get "$API_URL" 2>/dev/null)" || return 1
    latest_version="$(github_release_tag "$release_json")"
    [[ -n "$latest_version" ]] || return 1

    current="$(
        myapp --version 2>/dev/null |
            grep -oE '[0-9]+(\.[0-9]+)+' |
            head -n 1 ||
            true
    )"
    if [[ -n "$current" ]] && version_ge "$current" "$latest_version"; then
        echo "✅ Already up to date."
        return 0
    fi

    asset_name="myapp-linux-$(detect_arch).tar.gz"
    asset_url="$(github_release_asset_url "$release_json" "$asset_name")" ||
        return 1

    curl -fsSL -o "${TMP_DIR}/${asset_name}" "$asset_url" || return 1
    tar -xzf "${TMP_DIR}/${asset_name}" -C "$TMP_DIR" || return 1
    mkdir -p "$HOME/.local/bin" || return 1
    install_binary_atomic "${TMP_DIR}/myapp" "$HOME/.local/bin/myapp" ||
        return 1

    report_updates "${current:-unknown} → ${latest_version}"
}

header "MyApp update"
step_fn "📦 MyApp (archive): check and update" _update_myapp
footer
```

### Plugin contract

- Name files `update-{package}-{method}` and set `UI_NAME` to
  `{package}-{method}`.
- Source `~/.local/lib/update-ui.sh` and use `header`, `step_fn`, `footer`.
- Return non-zero from the update function on failure; do not call `exit`.
- Use `report_updates` only after a successful update.
- Put temporary files in `mktemp -d` and remove them via `_script_cleanup`.
- Use `as_root` for privileged commands and `ensure_sudo || return 1` before
  it when running directly. Request sudo only when privileged work is
  actually needed, not at script startup.
- Use `detect_arch` / `detect_arch_aliases` for architecture-specific assets,
  and `version_ge` for portable version comparisons.
- Parse GitHub API responses with `github_api_get`, `github_release_tag`, and
  `github_release_asset_url` rather than ad-hoc `grep -P`/`sed` pipelines.
- For `.deb` packages use `deb_package_version`, `deb_version_ge`, and
  `install_deb_package`; for archive binaries use `install_binary_atomic`.
- Set `GITHUB_TOKEN` to raise GitHub API rate limits. Extensions that query
  the GitHub API use `github_api_get`, which honors this token.

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for repository conventions.

---

## Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md).

---

## License

MIT