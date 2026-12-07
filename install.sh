#!/usr/bin/env bash
# Hitori Company installer (macOS only)
#
#   curl -fsSL https://raw.githubusercontent.com/kazuya83/hitori-company-releases/main/install.sh | bash
#
# Pin a version:  curl -fsSL ... | bash -s -- --version 0.1.0
#             or  curl -fsSL ... | HITORI_COMPANY_VERSION=0.1.0 bash
# Uninstall:      curl -fsSL ... | bash -s -- --uninstall
#
# What this script does:
#   1. Finds the latest release from the redirect of github.com/<repo>/releases/latest
#      (the GitHub API is not used, so the unauthenticated rate limit does not apply)
#   2. Downloads hitori-company-<version>-mac-arm64.dmg or -mac-x64.dmg for this Mac
#   3. Copies the app to /Applications/ひとりカンパニー.app
#   4. Removes the download flag (com.apple.quarantine) from the app.
#      The app is not signed or notarized by Apple, so without this step macOS blocks the first launch.
#
# Safety: only an app whose bundle identifier is io.github.kazuya83.hitoricompany is ever quit,
# replaced or removed. /Applications/ひとりカンパニー.app is overwritten only when it has that
# identifier; if an app with the same name but another identifier is there, the script stops.
# Before installing, the identifier of the app inside the .dmg is checked; if it is not
# io.github.kazuya83.hitoricompany, the script stops without changing anything.
#
# For testing (both are optional):
#   HITORI_COMPANY_DMG=/path/to/file.dmg
#       Use this .dmg instead of downloading one (the release lookup and download are skipped).
#   HITORI_COMPANY_APP_DIR=/path/to/dir
#       Install into / uninstall from this folder only, instead of /Applications.
#       The folder must already exist. In this mode a running copy of the app is not quit or relaunched.
#   Example (nothing in /Applications is touched):
#       mkdir -p /tmp/hc-test
#       HITORI_COMPANY_DMG=./hitori-company-0.1.0-mac-arm64.dmg HITORI_COMPANY_APP_DIR=/tmp/hc-test bash install.sh
#       HITORI_COMPANY_APP_DIR=/tmp/hc-test bash install.sh --uninstall
set -euo pipefail

REPO="kazuya83/hitori-company-releases"   # DRAFT: change if the repository name changes
DMG_PREFIX="hitori-company"
# The app is always installed as /Applications/${APP_NAME}.app
APP_NAME="ひとりカンパニー"
# Only bundles with this identifier are quit, replaced or removed (an unrelated app with the same name is left alone)
APP_ID="io.github.kazuya83.hitoricompany"
BUNDLE_IDS=("${APP_ID}")
TEST_DMG="${HITORI_COMPANY_DMG:-}"
TEST_APP_DIR="${HITORI_COMPANY_APP_DIR:-}"
VERSION="${HITORI_COMPANY_VERSION:-latest}"
MODE="install"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mWarning:\033[0m %s\n' "$*" >&2; }
die() { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<USAGE
Usage: install.sh [--version <x.y.z>] [--uninstall] [--help]
  --version <x.y.z>  Install this version instead of the latest (same as HITORI_COMPANY_VERSION=x.y.z)
  --uninstall        Remove the app (your data is left in place)
USAGE
}

while [ $# -gt 0 ]; do
  case "$1" in
    --uninstall) MODE="uninstall" ;;
    --version)
      [ $# -ge 2 ] || die "--version needs a value (example: --version 0.1.0)"
      VERSION="$2"; shift ;;
    --version=*) VERSION="${1#--version=}" ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "Unknown option: $1" ;;
  esac
  shift
done

[ "$(uname -s)" = "Darwin" ] || die "This app is for macOS only."

bundle_id_of() {
  /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null || true
}

is_ours() {
  local id
  id="$(bundle_id_of "$1")"
  for b in "${BUNDLE_IDS[@]}"; do
    [ "${id}" = "${b}" ] && return 0
  done
  return 1
}

is_running() {
  [ "$(osascript -e "application id \"$1\" is running" 2>/dev/null || echo false)" = "true" ]
}

# Quit the app before replacing or removing it (replacing a running app breaks its window)
quit_app() {
  QUIT_ANY=""
  if [ -n "${TEST_APP_DIR}" ]; then
    info "HITORI_COMPANY_APP_DIR is set, so a running app is not quit"
    return 0
  fi
  for b in "${BUNDLE_IDS[@]}"; do
    is_running "${b}" || continue
    info "The app is running, so it will quit first"
    osascript -e "tell application id \"${b}\" to quit" >/dev/null 2>&1 || true
    for _ in $(seq 1 30); do
      is_running "${b}" || break
      sleep 1
    done
    is_running "${b}" && return 1
    QUIT_ANY=1
  done
  return 0
}

if [ -n "${TEST_APP_DIR}" ]; then
  [ -d "${TEST_APP_DIR}" ] || die "HITORI_COMPANY_APP_DIR is not a folder: ${TEST_APP_DIR}"
  TEST_APP_DIR="$(cd "${TEST_APP_DIR}" && pwd)"
  app_dirs=("${TEST_APP_DIR}")
  info "Using HITORI_COMPANY_APP_DIR: ${TEST_APP_DIR}"
else
  app_dirs=(/Applications)
fi

if [ "${MODE}" = "uninstall" ]; then
  targets=()
  for d in "${app_dirs[@]}"; do
    p="${d}/${APP_NAME}.app"
    [ -d "${p}" ] || continue
    if is_ours "${p}"; then targets+=("${p}"); else warn "Skipped ${p} (it is a different app)"; fi
  done
  if [ "${#targets[@]}" -eq 0 ]; then
    info "The app was not found. Nothing was removed."
  else
    # Quit only when there is something to remove
    quit_app || die "The app did not quit. Quit it (⌘Q) and run this again."
    for p in "${targets[@]}"; do
      rm -rf "${p}" && info "Removed ${p}"
    done
  fi
  info "Your data was left in place: ${HOME}/Library/Application Support/${APP_ID}"
  info "Delete that folder yourself if you no longer need it."
  exit 0
fi

[ -z "${TEST_DMG}" ] || [ -f "${TEST_DMG}" ] || die "HITORI_COMPANY_DMG is not a file: ${TEST_DMG}"
[ -n "${TEST_DMG}" ] || command -v curl >/dev/null || die "curl is required"
command -v hdiutil >/dev/null || die "hdiutil is required"

case "$(uname -m)" in
  arm64) arch_label="arm64" ;;
  x86_64)
    # A Terminal running under Rosetta reports x86_64 on an Apple silicon Mac
    if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = "1" ]; then arch_label="arm64"; else arch_label="x64"; fi ;;
  *) die "Unsupported CPU: $(uname -m)" ;;
esac

tmp="$(mktemp -d)"
mnt="${tmp}/mnt"
cleanup() {
  hdiutil detach "${mnt}" -quiet >/dev/null 2>&1 || true
  rm -rf "${tmp}"
}
trap cleanup EXIT

if [ -n "${TEST_DMG}" ]; then
  info "Using HITORI_COMPANY_DMG (no download): ${TEST_DMG}"
  dmg_path="${TEST_DMG}"
  tag="local .dmg"
else
  info "Looking up the release (${VERSION})"
  if [ "${VERSION}" = "latest" ]; then
    final="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest")" \
      || die "Could not look up the latest release"
    tag="${final##*/}"
  else
    tag="v${VERSION#v}"
  fi
  case "${tag}" in
    v[0-9]*) ;;
    *) die "Release not found (${tag}). See https://github.com/${REPO}/releases" ;;
  esac
  ver="${tag#v}"

  dmg_name="${DMG_PREFIX}-${ver}-mac-${arch_label}.dmg"
  url="https://github.com/${REPO}/releases/download/${tag}/${dmg_name}"
  info "Downloading: ${dmg_name}"
  curl -fL --progress-bar -o "${tmp}/${dmg_name}" "${url}" \
    || die "Download failed: ${dmg_name} (check that version ${ver} exists at https://github.com/${REPO}/releases)"
  dmg_path="${tmp}/${dmg_name}"
fi

mkdir -p "${mnt}"
hdiutil attach "${dmg_path}" -nobrowse -readonly -quiet -mountpoint "${mnt}" || die "Could not open the .dmg"
src="$(find "${mnt}" -maxdepth 1 -name '*.app' -print | head -n1)"
[ -n "${src}" ] || die "No app was found inside the .dmg"
# Stop before changing anything if the app in the .dmg is not this app
src_id="$(bundle_id_of "${src}")"
[ "${src_id}" = "${APP_ID}" ] \
  || die "The app in the .dmg has the identifier '${src_id:-unknown}', not ${APP_ID}. Nothing was changed."

if [ -n "${TEST_APP_DIR}" ]; then
  dest="${TEST_APP_DIR}"
else
  dest=/Applications
  [ -w "${dest}" ] || die "Cannot write to ${dest}. Run this from an administrator account."
fi
dest_app="${dest}/${APP_NAME}.app"

# Overwrite only when the app already there is this app (same identifier). Check before quitting anything.
if [ -e "${dest_app}" ] && ! is_ours "${dest_app}"; then
  die "${dest_app} is a different app with the same name. Nothing was changed. Move it away and run this again."
fi

quit_app || die "The app did not quit. Quit it (⌘Q) and run this again."
relaunch="${QUIT_ANY}"

if [ -e "${dest_app}" ]; then
  is_ours "${dest_app}" || die "${dest_app} is a different app with the same name. Nothing was changed."
  rm -rf "${dest_app}"
fi

cp -R "${src}" "${dest_app}"
hdiutil detach "${mnt}" -quiet >/dev/null 2>&1 || true
# The app is not signed or notarized, so remove the download flag that macOS added
xattr -dr com.apple.quarantine "${dest_app}" 2>/dev/null || true
info "Installed: ${dest_app} (${tag}, ${arch_label})"

if [ -n "${relaunch}" ]; then
  info "Relaunching the app"
  open "${dest_app}" || true
fi

# What the app needs (warnings only; nothing is installed for you)
command -v claude >/dev/null || warn "Claude Code (claude) was not found. Install it and set it up yourself before using the app."
command -v git >/dev/null || warn "git was not found. Please install it."
command -v gh >/dev/null || warn "GitHub CLI (gh) was not found. Please install it and sign in (gh auth login)."

echo
info "To launch: open \"${dest_app}\""
