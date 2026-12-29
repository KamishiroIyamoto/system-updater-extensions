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
| `update-opencode-deb` | [OpenCode](https://github.com/anomalyco/opencode) | `apt`, `curl` |
| `update-opencode-archive` | [OpenCode](https://github.com/anomalyco/opencode) | `curl` |
| `update-hiddify-deb` | [Hiddify app](https://github.com/hiddify/hiddify-app) | `apt`, `curl` |
| `update-kubo-archive` | [Kubo](https://github.com/ipfs/kubo) | `curl` |
| `update-ipfs-desktop-deb` | [IPFS Desktop](https://github.com/ipfs/ipfs-desktop) | `apt`, `curl` |
| `update-rscode-deb` | [RSCode](https://github.com/rokartur/rscode) | `apt`, `curl` |
| `update-ayugram-flatpak` | [AyuGram Desktop](https://github.com/AyuGram/AyuGramDesktop) | `flatpak`, `curl` |
| `update-happ-desktop-deb` | [Happ Desktop](https://github.com/Happ-proxy/happ-desktop) | `apt`, `curl` |
| `update-mtproxy-checker-gui-deb` | [MTProxy Checker GUI](https://github.com/KamishiroIyamoto/mtproxy-checker-gui) | `apt`, `curl` |
| `update-mtproxy-checker-deb` | [MTProxy Checker CLI](https://github.com/KamishiroIyamoto/mtproxy-checker) | `apt`, `curl` |
| `update-kafkalet-archive` | [kafkalet](https://github.com/sneiko/kafkalet) | `curl` |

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
update-{package-name}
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

## Contributing

See [CONTRIBUTING.md](docs/CONTRIBUTING.md).

---

## License

MIT