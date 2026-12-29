#!/usr/bin/env bash
# Makes the downloads of our fork of OpenCode: the Linux and Windows files in
# out/opencode, and the unsigned Mac programs in out/opencode-mac, for mac.sh to
# sign. Nothing is published.
#
# Usage: ./opencode.sh VERSION      VERSION is a date, such as 2026.12.29
#
# FORKS is a folder with checkouts of github.com/osc508/opencode, opentui and
# typescript in it, called opencode-osc508, opentui-osc508 and typescript.
# OpenCode's package.json files expect the others there. Use real folders and
# not links, because Bun follows links before it looks for the others.
#
# Needs Linux with Bun, Zig, Node, zip and dpkg-deb. The packages that it
# downloads for every system take about 6 GB.
set -euo pipefail
cd "$(dirname "$0")"
version=${1:?usage: ./opencode.sh VERSION}
scripts=$PWD
out=$PWD/out
forks=$(realpath "${FORKS:-../..}")
src=$forks/opencode-osc508
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source ./common.sh

# Installing changes bun.lock, because of the packages that come from folders.
git -C "$src" diff --quiet -- . ':!bun.lock' || { echo "$src has changes that aren't committed" >&2; exit 1; }
for dir in "$forks/opentui-osc508" "$forks/typescript"; do check_clean "$dir"; done

(cd "$forks/typescript" && npm install --no-audit --no-fund --no-package-lock && npm run build)
(cd "$forks/opentui-osc508" && bun install --frozen-lockfile && cd packages/core && bun run build:lib)
(cd "$src" && bun install --os='*' --cpu='*')
curl -sSfL "https://raw.githubusercontent.com/oven-sh/bun/bun-v$(bun --version)/LICENSE.md" -o "$work/bun.md"

# The channel turns on support for screen readers, keeps this version's
# sessions apart from the official one's, and stops it from replacing itself
# with that. The browser interface isn't included.
export OPENCODE_CHANNEL=osc508
OPENCODE_VERSION=$(jq -r .version "$src/packages/cli/package.json")-osc508.${version//./}
export OPENCODE_VERSION
time=$(git -C "$src" log -1 --format=%ct)
rm -rf "$out/opencode" "$out/opencode-mac"
mkdir -p "$out/opencode"
for target in linux-x64-baseline linux-arm64 windows-x64-baseline windows-arm64 darwin-x64-baseline darwin-arm64; do
  os=${target%%-*} arch=${target#*-} ext=
  [[ $arch == x64* ]] && arch=amd64
  [[ $os == windows ]] && ext=.exe
  (cd "$src/packages/cli" && OPENCODE_TARGET=$target bun run script/build.ts \
    --skip-install --skip-web-ui --outdir="$work/build")
  dir=$work/opencode-$os-$arch
  [[ $os == darwin ]] && dir=$out/opencode-mac/$arch/opencode
  mkdir -p "$dir"
  mv "$work/build/cli-$target/bin/opencode$ext" "$dir/opencode$ext"
  readme opencode "$src" > "$dir/README.txt"
  bun "$scripts/opencode-licenses.mjs" "$src" "$(sed 's/windows/win32/; s/-baseline//' <<< "$target")" "$work/bun.md" > "$dir/LICENSES.txt"
  if [[ $os != darwin ]]; then
    archive opencode "$version" "$os" "$arch" "$dir" "$time"
    rm -rf "$dir" "$work/deb-opencode-$arch"
  fi
done
checksums "$out/opencode"
