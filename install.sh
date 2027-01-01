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

if [ "$(id -u)" -eq 0 ]; then
  install -d "$PREFIX"
  install -m 0755 "$binary" "$PREFIX/ntxm-remote"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
elif [ -w "$PREFIX" ]; then
  install -m 0755 "$binary" "$PREFIX/ntxm-remote"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
else
  dest="${HOME}/.local/bin"
  install -d "$dest"
  install -m 0755 "$binary" "$dest/ntxm-remote"
  PREFIX="$dest"
  printf 'Installed %s/ntxm-remote\n' "$PREFIX"
  case ":$PATH:" in
    *:"$dest":*) ;;
    *) printf 'Add %s to PATH.\n' "$dest" ;;
  esac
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