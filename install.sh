#!/bin/sh
# Install the NTXM Remote Desktop MCP Linux server CLI from the public release.
# Usage: curl -fsSL https://raw.githubusercontent.com/techxcelerate/remote-desktop-mcp/main/install.sh | sh
set -eu

REPO="${NTXM_REPO:-techxcelerate/remote-desktop-mcp}"
VERSION="${NTXM_VERSION:-latest}"
PREFIX="${NTXM_PREFIX:-/usr/local/bin}"

die() {
  printf 'ntxm install: %s\n' "$*" >&2
  exit 1
}

need() {
  command -v "$1" >/dev/null 2>&1 || die "Need $1 on PATH."
}

need uname
need tar
need install
need mktemp

os="$(uname -s)"
[ "$os" = Linux ] || die "This installer supports Linux servers only."

machine="$(uname -m)"
case "$machine" in
  x86_64|amd64) arch=x86_64 ;;
  aarch64|arm64) arch=aarch64 ;;
  *) die "Unsupported architecture: $machine. Use x86_64 or aarch64." ;;
esac

asset="ntxm-remote-linux-${arch}.tar.gz"
if [ "$VERSION" = latest ]; then
  url="https://github.com/${REPO}/releases/latest/download/${asset}"
else
  url="https://github.com/${REPO}/releases/download/${VERSION}/${asset}"
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

printf 'Downloading %s\n' "$url"
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$url" -o "$tmpdir/$asset"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$tmpdir/$asset" "$url"
else
  die "Need curl or wget."
fi

tar -xzf "$tmpdir/$asset" -C "$tmpdir"
binary=""
for candidate in "$tmpdir/ntxm-remote" "$tmpdir/"*/ntxm-remote; do
  if [ -f "$candidate" ]; then
    binary="$candidate"
    break
  fi
done
[ -n "$binary" ] || die "The archive did not contain ntxm-remote."

resolve_path() {
  if command -v readlink >/dev/null 2>&1; then
    readlink -f "$1" 2>/dev/null && return 0
  fi
  if command -v realpath >/dev/null 2>&1; then
    realpath "$1" 2>/dev/null && return 0
  fi
  printf '%s\n' "$1"
}

warn_existing_copies() {
  dest="$1"
  dest_real="$(resolve_path "$dest/ntxm-remote" 2>/dev/null || printf '%s' "$dest/ntxm-remote")"
  found=0
  seen=""
  oldifs=$IFS
  IFS=:
  for dir in $PATH; do
    [ -n "$dir" ] || dir=.
    candidate="$dir/ntxm-remote"
    if [ ! -e "$candidate" ]; then
      continue
    fi
    real="$(resolve_path "$candidate")"
    case ":$seen:" in
      *:"$real":*) continue ;;
    esac
    seen="$seen:$real"
    if [ "$real" != "$dest_real" ]; then
      printf 'Warning: ntxm-remote is already installed at %s\n' "$candidate" >&2
      found=1
    fi
  done
  IFS=$oldifs
  if [ "$found" -eq 1 ]; then
    printf 'Warning: installing another copy can leave different ntxm-remote binaries on PATH.\n' >&2
  fi
}

if [ "$(id -u)" -eq 0 ]; then
  warn_existing_copies "$PREFIX"
  install -d "$PREFIX"
  install -m 0755 "$binary" "$PREFIX/ntxm-remote"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
elif [ -w "$PREFIX" ]; then
  warn_existing_copies "$PREFIX"
  install -m 0755 "$binary" "$PREFIX/ntxm-remote"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
else
  dest="${HOME}/.local/bin"
  warn_existing_copies "$dest"
  install -d "$dest"
  install -m 0755 "$binary" "$dest/ntxm-remote"
  PREFIX="$dest"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
  case ":$PATH:" in
    *:"$dest":*) ;;
    *) printf 'Add %s to PATH.\n' "$dest" ;;
  esac
fi

copies=0
seen=""
oldifs=$IFS
IFS=:
for dir in $PATH; do
  [ -n "$dir" ] || dir=.
  candidate="$dir/ntxm-remote"
  if [ ! -e "$candidate" ]; then
    continue
  fi
  real="$(resolve_path "$candidate")"
  case ":$seen:" in
    *:"$real":*) continue ;;
  esac
  seen="$seen:$real"
  copies=$((copies + 1))
done
IFS=$oldifs
if [ "$copies" -gt 1 ]; then
  printf 'Warning: more than one ntxm-remote is on PATH. doctor lists every copy.\n' >&2
fi

cat <<EOF

Next steps (run as the unprivileged account that will own the gateway):
  ntxm-remote setup
  ntxm-remote doctor
  ntxm-remote gateway start
  ntxm-remote gateway test
  ntxm-remote connection --show-token

Optional:
  ntxm-remote autostart on
  sudo ntxm-remote service install --system --as "\$(id -un)"
  ntxm-remote network install
  ntxm-remote network login
EOF