#!/usr/bin/env bash
# bump.sh TRAIN: point Formula/yurt.rb at a published release, for example
#   scripts/bump.sh playground-2026.12.23-05b5f56.2
# The checksum is of the bytes downloaded here, compared with GitHub's.
set -euo pipefail
train=${1:?usage: bump.sh playground-<date>-<rev>}
case $train in playground-[0-9]*) ;; *) echo "not a train: $train" >&2; exit 2 ;; esac
formula=$(cd "$(dirname "$0")/.." && pwd)/Formula/yurt.rb
name=yurt-aarch64-apple-darwin.tar.xz
tag=desktop-$train
url=https://github.com/YurtOS/yurt-playground/releases/download/$tag/$name
sha=$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)
listed=$(curl -fsSL "https://api.github.com/repos/YurtOS/yurt-playground/releases/tags/$tag" |
  jq -r --arg n "$name" '.assets[] | select(.name == $n) | .digest')
[ "sha256:$sha" = "$listed" ] || { echo "$url is $sha, but GitHub lists $listed" >&2; exit 1; }
sed -i.bak -e "s|^  url \".*\"|  url \"$url\"|" \
  -e "s|^  version \".*\"|  version \"${train#playground-}\"|" \
  -e "s|^  sha256 \".*\"|  sha256 \"$sha\"|" "$formula"
rm "$formula.bak"
grep -E '^  (url|version|sha256) ' "$formula"
