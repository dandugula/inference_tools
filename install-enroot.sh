#!/usr/bin/env bash
set -euo pipefail

# Download and install the latest Enroot amd64 Debian package.
# Usage: bash download-enroot.sh [destination_directory]

for tool in curl python3; do
  command -v "$tool" >/dev/null || { echo "Missing required command: $tool" >&2; exit 1; }
done

if [[ "$(uname -m)" != x86_64 ]]; then
  echo "This script downloads the amd64 package; unsupported architecture: $(uname -m)" >&2
  exit 1
fi

destination=${1:-"$HOME/shared"}
mkdir -p "$destination"
destination=$(cd "$destination" && pwd -P)

release=$(curl -fsSL https://api.github.com/repos/NVIDIA/enroot/releases/latest)
asset=$(python3 -c '
import json, re, sys
release = json.load(sys.stdin)
assets = [a for a in release["assets"] if re.fullmatch(r"enroot_[^/]+_amd64\.deb", a["name"])]
if len(assets) != 1:
    sys.exit("Expected one amd64 Enroot .deb asset; found %d" % len(assets))
print(assets[0]["name"] + "\t" + assets[0]["browser_download_url"])
' <<< "$release")
IFS=$'\t' read -r filename url <<< "$asset"
curl -fL --retry 3 "$url" -o "$destination/$filename"
echo "Downloaded $destination/$filename"
sudo apt install -y "$destination/$filename"
