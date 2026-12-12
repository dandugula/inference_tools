#!/usr/bin/env bash
set -euo pipefail

# Install Zellij on Ubuntu/Debian using the official GitHub release binary.
# Usage: bash install-zellij.sh [version]
# Omit version to install the latest release.

if [[ "$(uname -s)" != Linux ]]; then
  echo "This installer supports Linux only." >&2
  exit 1
fi

arch=$(uname -m)
case "$arch" in
  x86_64|amd64) asset_arch=x86_64 ;;
  aarch64|arm64) asset_arch=aarch64 ;;
  *) echo "Unsupported architecture: $arch" >&2; exit 1 ;;
esac

command -v curl >/dev/null || { echo "curl is required" >&2; exit 1; }
command -v tar >/dev/null || { echo "tar is required" >&2; exit 1; }

version=${1:-}
if [[ -z "$version" ]]; then
  release_json=$(curl -fsSL https://api.github.com/repos/zellij-org/zellij/releases/latest)
  version=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])' <<< "$release_json")
fi
version=${version#v}
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
archive="zellij-${asset_arch}-unknown-linux-musl.tar.gz"
url="https://github.com/zellij-org/zellij/releases/download/v${version}/${archive}"
curl -fL "$url" -o "$tmpdir/$archive"
tar -xzf "$tmpdir/$archive" -C "$tmpdir"

install_dir=${INSTALL_DIR:-/usr/local/bin}
if [[ ! -w "$install_dir" ]]; then
  if command -v sudo >/dev/null; then sudo install -m 0755 "$tmpdir/zellij" "$install_dir/zellij"
  else echo "Cannot write to $install_dir; set INSTALL_DIR or run as root." >&2; exit 1; fi
else
  install -m 0755 "$tmpdir/zellij" "$install_dir/zellij"
fi

"$install_dir/zellij" --version

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zellij"
mkdir -p "$config_dir"
if [[ ! -e "$config_dir/config.kdl" ]]; then
  printf 'keybinds preset="unlock-first" {}\n' > "$config_dir/config.kdl"
fi
