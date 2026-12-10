#!/usr/bin/env bash
set -euo pipefail

# Find the newest base-nightly-<40-character SHA> tag on Docker Hub, clone
# vLLM at that commit, import its image into Enroot and start with source mounted.
# Usage: bash start-vllm-rocm-base-nightly.sh
# Run as your regular user; requires curl, python3, git, enroot and network access.

for tool in curl python3 git enroot; do
  command -v "$tool" >/dev/null || {
    echo "Missing required command: $tool" >&2
    exit 1
  }
done

# Docker Hub returns tags in descending update order. Scan pages until a
# SHA-pinned nightly tag is found; the mutable base-nightly tag is excluded.
tag=$(
  python3 - <<'PY'
import json, re, urllib.request
url = 'https://hub.docker.com/v2/repositories/vllm/vllm-openai-rocm/tags?page_size=100&ordering=last_updated'
while url:
    with urllib.request.urlopen(url, timeout=30) as response:
        page = json.load(response)
    for item in page['results']:
        if re.fullmatch(r'base-nightly-[0-9a-f]{40}', item['name']):
            print(item['name'])
            raise SystemExit(0)
    url = page['next']
raise SystemExit('No base-nightly-<sha> tag found on Docker Hub')
PY
)
sha=${tag#base-nightly-}
branch="base-nightly-$sha"
name="vllm-rocm-$sha"
output_dir=${ENROOT_IMAGE_DIR:-"$HOME/shared"}
repo_dir=${VLLM_SOURCE_DIR:-"$HOME/vllm"}
mkdir -p "$output_dir" "$HOME/shared"
output_dir=$(cd "$output_dir" && pwd -P)
sqsh="$output_dir/$name.sqsh"
# Enroot bind mounts need their destination directories to exist in the container.
enroot start --mount "$repo_dir:/workspace/vllm:none:bind,rw" --mount "$shared_dir:/workspace/shared:none:bind,rw" "$name"
# Never replace an existing container or squashfs silently.
if [[ -e "$sqsh" ]] || enroot list | grep -Fx "$name" >/dev/null; then
  echo "Image or container $name already exists; remove it before rerunning." >&2
  exit 1
fi

if [[ ! -e "$repo_dir" ]]; then
  git clone --depth 1 --no-checkout https://github.com/vllm-project/vllm.git "$repo_dir"
elif [[ ! -d "$repo_dir/.git" ]]; then
  echo "$repo_dir exists but is not a Git checkout" >&2
  exit 1
fi
repo_dir=$(cd "$repo_dir" && pwd -P)
shared_dir=$(cd "$HOME/shared" && pwd -P)
git -C "$repo_dir" fetch --depth 1 origin
if ! git -C "$repo_dir" cat-file -e "$sha^{commit}" 2>/dev/null; then
  git -C "$repo_dir" fetch --depth 1 origin "$sha"
fi
if git -C "$repo_dir" show-ref --verify --quiet "refs/heads/$branch"; then
  [[ "$(git -C "$repo_dir" rev-parse "$branch")" == "$sha" ]] || {
    echo "Existing branch $branch does not point to $sha" >&2
    exit 1
  }
  git -C "$repo_dir" switch "$branch"
else
  git -C "$repo_dir" switch -c "$branch" "$sha"
fi

echo "Importing vllm/vllm-openai-rocm:$tag"
enroot import -o "$sqsh" "docker://vllm/vllm-openai-rocm:$tag"
enroot create --name "$name" "$sqsh"
echo "Starting $name with $repo_dir at /workspace/vllm and $shared_dir at /workspace/shared"
enroot start --mount "$repo_dir:/workspace/vllm:rw" --mount "$shared_dir:/workspace/shared:rw" "$name"
