#!/usr/bin/env bash
# Updates the Homebrew cask and the Scoop manifest of Ectoplasm to its latest
# release. It changes files only, and publishes nothing.
#
# Usage: ./ectoplasm.sh
# Needs curl and jq.
set -euo pipefail
cd "$(dirname "$0")/.."
releases=https://github.com/osc508/ectoplasm/releases
tag=$(basename "$(curl -fsSo /dev/null -w '%{redirect_url}' "$releases/latest")")
version=${tag#v}
[[ $version =~ ^20[0-9.]+$ ]] || { echo "not a release: $tag" >&2; exit 1; }
sums=$(curl -fsSL "$releases/download/$tag/SHA256SUMS.txt")
sum() { awk -v file="$1" '$2 == file { print $1; found = 1 } END { exit !found }' <<< "$sums"; }

# A release without changes for the Mac has the same file as the one before, and
# then the cask stays as it is, so that nobody downloads it again.
mac=$(sum Ectoplasm-macos.zip)
if ! grep -q "sha256 \"$mac\"" Casks/ectoplasm.rb; then
  sed -e "s/^  version \".*\"/  version \"$version\"/" -e "s/^  sha256 \".*\"/  sha256 \"$mac\"/" Casks/ectoplasm.rb > Casks/ectoplasm.rb.new
  mv Casks/ectoplasm.rb.new Casks/ectoplasm.rb
fi

windows=$(sum Ectoplasm-windows-amd64.zip)
jq -n --indent 4 --arg v "$version" --arg hash "$windows" --arg url "$releases/download/$tag/Ectoplasm-windows-amd64.zip" '{
  version: $v,
  description: "Terminal emulator with OSC 508 support for screen readers",
  homepage: "https://osc508.github.io/downloads/ectoplasm/",
  license: "MIT",
  architecture: { "64bit": { url: $url, hash: $hash, extract_dir: "ectoplasm" } },
  bin: "ectoplasm.com",
  shortcuts: [["ectoplasm.exe", "Ectoplasm"]]
}' > bucket/ectoplasm.json
echo "Ectoplasm $version"
