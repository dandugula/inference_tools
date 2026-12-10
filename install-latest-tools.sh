#!/usr/bin/env bash
set -euo pipefail

# Install latest upstream Linux x86_64 releases into ~/tools/bin.
# Adds the directory to ~/.bashrc for future interactive Bash sessions.
command -v curl >/dev/null || { echo 'curl is required' >&2; exit 1; }
command -v jq >/dev/null || { echo 'jq is required' >&2; exit 1; }
command -v tar >/dev/null || { echo 'tar is required' >&2; exit 1; }

BIN_DIR="$HOME/tools/bin"
mkdir -p "$BIN_DIR"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

fetch_release() {
  local repo="$1" asset_pattern="$2" executable="$3" api="$TMP_DIR/release.json" url archive extracted
  curl -fsSL "https://api.github.com/repos/$repo/releases/latest" -o "$api"
  url=$(jq -r --arg pattern "$asset_pattern" '.assets[] | select(.name | test($pattern)) | .browser_download_url' "$api" | head -n1)
  [[ -n "$url" && "$url" != null ]] || { echo "No matching release asset for $repo ($asset_pattern)" >&2; return 1; }
  archive="$TMP_DIR/${url##*/}"
  curl -fsSL "$url" -o "$archive"
  mkdir "$TMP_DIR/unpack"
  case "$archive" in
    *.tar.gz|*.tgz) tar -xzf "$archive" -C "$TMP_DIR/unpack" ;;
    *.tar.xz) tar -xJf "$archive" -C "$TMP_DIR/unpack" ;;
    *.zip) unzip -q "$archive" -d "$TMP_DIR/unpack" ;;
    *) echo "Unsupported archive: $archive" >&2; return 1 ;;
  esac
  extracted=$(find "$TMP_DIR/unpack" -type f -name "$executable" -print -quit)
  [[ -n "$extracted" ]] || { echo "Could not find $executable in $archive" >&2; return 1; }
  install -m 0755 "$extracted" "$BIN_DIR/$executable"
  rm -rf "$TMP_DIR/unpack" "$archive"
}

fetch_release junegunn/fzf 'linux_amd64.*\.tar\.gz$' fzf
fetch_release sharkdp/bat 'x86_64-unknown-linux-gnu.*\.tar\.gz$' bat
fetch_release BurntSushi/ripgrep 'x86_64-unknown-linux-gnu.*\.tar\.gz$' rg
fetch_release sharkdp/fd 'x86_64-unknown-linux-gnu.*\.tar\.gz$' fd
fetch_release cli/cli 'gh_[0-9].*_linux_amd64\.tar\.gz$' gh
fetch_release sxyazi/yazi 'gitui-linux-x86_64.*\.tar\.gz$' gitui
fetch_release starship/starship 'x86_64-unknown-linux-gnu\.tar\.gz$' starship
fetch_release ajeetdsouza/zoxide 'x86_64-unknown-linux-musl\.tar\.gz$' zoxide

PROFILE="$HOME/.bashrc"
PATH_LINE='export PATH="$HOME/tools/bin:$PATH"'
touch "$PROFILE"
grep -Fqx "$PATH_LINE" "$PROFILE" || printf '\n%s\n' "$PATH_LINE" >> "$PROFILE"
export PATH="$BIN_DIR:$PATH"
echo "Installed fzf, bat, rg, fd, gh, gitui, starship, and zoxide in $BIN_DIR"
echo 'PATH update saved to ~/.bashrc (takes effect in new Bash sessions).'
