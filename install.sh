#!/bin/bash
set -euo pipefail

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

REPO_OWNER="KamishiroIyamoto"
REPO_NAME="system-updater-extensions"
BRANCH="main"
REPO_RAW="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${BRANCH}"
API_BASE="https://api.github.com/repos/${REPO_OWNER}/${REPO_NAME}"

INSTALL_BIN="${HOME}/.local/bin"
UI_LIB="${HOME}/.local/lib/update-ui.sh"

AUTH_ARGS=()
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    AUTH_ARGS=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi

# -----------------------------------------------------------------------------
# Local repository detection
# -----------------------------------------------------------------------------

LOCAL_SOURCE=""
_SELF="${BASH_SOURCE[0]:-}"

if [[ -n "$_SELF" && -f "$_SELF" ]]; then
    _SCRIPT_DIR="$(cd "$(dirname "$_SELF")" && pwd)"
    if [[ -f "${_SCRIPT_DIR}/install.sh" ]] &&
       compgen -G "${_SCRIPT_DIR}/update-*" >/dev/null 2>&1; then
        LOCAL_SOURCE="$_SCRIPT_DIR"
    fi
fi

# -----------------------------------------------------------------------------
# Discovery state
# -----------------------------------------------------------------------------

AVAILABLE=()

# -----------------------------------------------------------------------------
# Discovery
# -----------------------------------------------------------------------------

discover_extensions() {
    AVAILABLE=()

    if [[ -n "$LOCAL_SOURCE" ]]; then
        local file name

        for file in "${LOCAL_SOURCE}"/update-*; do
            [[ -f "$file" ]] || continue
            name="${file##*/update-}"
            AVAILABLE+=("$name")
        done

        if (( ${#AVAILABLE[@]} == 0 )); then
            echo "❌ No extensions found next to install.sh." >&2
            return 1
        fi

        return 0
    fi

    if ! command -v curl >/dev/null 2>&1; then
        echo "❌ curl is required to fetch the extension list." >&2
        return 1
    fi

    local tree_json
    tree_json="$(curl "${AUTH_ARGS[@]}" -fsSL "${API_BASE}/git/trees/${BRANCH}" 2>/dev/null || true)"

    if [[ -z "$tree_json" ]]; then
        echo "❌ Could not fetch the extension list from GitHub." >&2
        echo "   API: ${API_BASE}/git/trees/${BRANCH}" >&2
        echo "   Check REPO_OWNER, REPO_NAME and BRANCH." >&2
        return 1
    fi

    local name
    while IFS= read -r name; do
        [[ -n "$name" ]] && AVAILABLE+=("$name")
    done < <(
        echo "$tree_json" |
            grep -oE '"path":[[:space:]]*"update-[^"]+"' |
            sed -E 's/.*"update-([^"]+)"/\1/' |
            sort -u
    )

    if (( ${#AVAILABLE[@]} == 0 )); then
        echo "❌ No extensions found in ${REPO_OWNER}/${REPO_NAME}@${BRANCH}." >&2
        return 1
    fi

    return 0
}

# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------

is_available() {
    local needle="$1" item
    for item in "${AVAILABLE[@]}"; do
        [[ "$item" == "$needle" ]] && return 0
    done
    return 1
}

list_extensions() {
    local name

    for name in "${AVAILABLE[@]}"; do
        printf '  %s\n' "$name"
    done
}

usage() {
    cat <<EOF
Usage: install.sh [extension ...]

Install one or more system-updater extensions.

Extensions are named:
  <package>-<method>

Example:
  opencode-archive

Available extensions are discovered from:
  ${REPO_OWNER}/${REPO_NAME}@${BRANCH}

Options:
  --list, -l    List available extensions
  --all,  -a    Install every available extension (default)
  --help, -h    Show this help

Environment:
  GITHUB_TOKEN  Optional token to raise GitHub API rate limits.

Examples:
  install.sh                        # install everything
  install.sh ayugram-flatpak        # install one specific method
  install.sh ayugram                # install every ayugram method
  install.sh ayugram rscode-deb     # install specific extensions

Extensions are installed to:
  ${INSTALL_BIN}

After installation, run:
  u

The main updater discovers ~/.local/bin/update-* automatically.
EOF
}

install_extension() {
    local name="$1"
    local filename="update-${name}"
    local destination="${INSTALL_BIN}/${filename}"

    local tmp_file
    tmp_file="$(mktemp "${INSTALL_BIN}/.${filename}.XXXXXX")" || {
        echo "❌ Failed to create a temporary file in ${INSTALL_BIN}." >&2
        return 1
    }

    if [[ -n "$LOCAL_SOURCE" && -f "${LOCAL_SOURCE}/${filename}" ]]; then
        if ! install -m 0755 "${LOCAL_SOURCE}/${filename}" "$tmp_file"; then
            rm -f "$tmp_file"
            echo "❌ Failed to install: ${filename}" >&2
            return 1
        fi
    elif ! curl "${AUTH_ARGS[@]}" -fsSL "${REPO_RAW}/${filename}" -o "$tmp_file"; then
        rm -f "$tmp_file"
        echo "❌ Failed to download: ${filename}" >&2
        return 1
    fi

    if ! chmod 0755 "$tmp_file" || ! mv -f "$tmp_file" "$destination"; then
        rm -f "$tmp_file"
        echo "❌ Failed to install: ${filename}" >&2
        return 1
    fi

    echo "✅ Installed: ${destination}"
}

resolve_selection() {
    local -a resolved=()
    local name avail matched

    for name in "${SELECTED[@]}"; do
        if is_available "$name"; then
            resolved+=("$name")
            continue
        fi

        matched=0
        for avail in "${AVAILABLE[@]}"; do
            if [[ "$avail" == "$name-"* ]]; then
                resolved+=("$avail")
                matched=1
            fi
        done

        if (( matched == 0 )); then
            echo "❌ Unknown extension: ${name}" >&2
            echo "" >&2
            echo "Available:" >&2
            list_extensions >&2
            exit 1
        fi
    done

    local -a unique=()
    local existing duplicate
    for name in "${resolved[@]}"; do
        duplicate=0
        for existing in "${unique[@]}"; do
            if [[ "$existing" == "$name" ]]; then
                duplicate=1
                break
            fi
        done
        if (( duplicate == 0 )); then
            unique+=("$name")
        fi
    done

    SELECTED=("${unique[@]}")
}

# -----------------------------------------------------------------------------
# Argument parsing
# -----------------------------------------------------------------------------

SELECTED=()
FORCE_ALL=0

for arg in "$@"; do
    case "$arg" in
        --help|-h)
            echo ""
            usage
            exit 0
            ;;
        --list|-l)
            discover_extensions || exit 1
            echo ""
            echo "✅ Available extensions:"
            echo ""
            list_extensions
            echo ""
            echo "Description in README.md."
            exit 0
            ;;
        --all|-a)
            FORCE_ALL=1
            ;;
        -*)
            echo ""
            echo "❌ Unknown option: $arg" >&2
            usage >&2
            exit 1
            ;;
        *)
            SELECTED+=("$arg")
            ;;
    esac
done

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------

discover_extensions || exit 1

if (( FORCE_ALL == 1 )) || (( ${#SELECTED[@]} == 0 )); then
    SELECTED=("${AVAILABLE[@]}")
else
    resolve_selection
fi

if ! mkdir -p "$INSTALL_BIN"; then
    echo "❌ Could not create ${INSTALL_BIN}." >&2
    exit 1
fi

echo "📦 Installing system-updater extensions..."
echo ""

if [[ ! -f "$UI_LIB" ]]; then
    echo "⚠️  Warning: ${UI_LIB} was not found." >&2
    echo "   Extensions need the shared UI library." >&2
    echo "   Install the core first:" >&2
    echo "   https://github.com/${REPO_OWNER}/system-updater" >&2
    echo ""
elif ! grep -q 'github_release_tag' "$UI_LIB" 2>/dev/null; then
    echo "⚠️  Warning: ${UI_LIB} is outdated." >&2
    echo "   These extensions need the current plugin helper functions." >&2
    echo "   Update the core first:" >&2
    echo "   https://github.com/${REPO_OWNER}/system-updater" >&2
    echo ""
fi

echo "Extensions to install:"
for name in "${SELECTED[@]}"; do
    printf '  • %s\n' "$name"
done
echo ""

install_failures=0
for name in "${SELECTED[@]}"; do
    install_extension "$name" || install_failures=$(( install_failures + 1 ))
done

if (( install_failures > 0 )); then
    echo ""
    echo "❌ Failed to install ${install_failures} extension(s)." >&2
    exit 1
fi

echo ""
echo "✅ Done."
echo ""
echo "Run:"
echo "  u"
echo ""
echo "These extensions are discovered automatically by u."