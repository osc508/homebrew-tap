#!/usr/bin/env bash
# Writes the Homebrew casks and Scoop manifests for what's in out/. Run it
# after build.sh or opencode.sh, and mac.sh. It changes files only, and publishes nothing.
#
# Usage: ./packages.sh VERSION
# PROGRAMS picks one of them, as in build.sh.
set -euo pipefail
cd "$(dirname "$0")"
source ./common.sh
version=${1:?usage: ./packages.sh VERSION}
tap=..
base=${BASE:-https://github.com/osc508}
sum() { shasum -a 256 "out/$p/$1" | cut -d' ' -f1; }

mkdir -p "$tap/bucket"
for p in ${PROGRAMS:-fzf lazygit}; do
  case $p in
    fzf) title="fzf with OSC 508" desc="Fuzzy finder that describes its interface to screen readers" ;;
    lazygit) title="lazygit with OSC 508" desc="Git interface that describes itself to screen readers" ;;
    opencode) title="OpenCode with OSC 508" desc="AI coding agent that describes its interface to screen readers" ;;
  esac
  if [[ $p == opencode ]]; then
    # One file for each processor. The others have one for both.
    mac="    arch arm: \"arm64\", intel: \"amd64\"

    sha256 arm:   \"$(sum "$p-macos-arm64.zip")\",
           intel: \"$(sum "$p-macos-amd64.zip")\"

    url \"$base/$p/releases/download/osc508-#{version}/$p-macos-#{arch}.zip\""
  else
    mac="    sha256 \"$(sum "$p-macos.zip")\"

    url \"$base/$p/releases/download/osc508-#{version}/$p-macos.zip\""
  fi
  cat > "$tap/Casks/$p.rb" <<CASK
cask "$p" do
  version "$version"

  on_macos do
$mac

    depends_on macos: :ventura

    binary "$p/$p"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "$(sum "$p-linux-arm64.tar.gz")",
           x86_64_linux: "$(sum "$p-linux-amd64.tar.gz")"

    url "$base/$p/releases/download/osc508-#{version}/$p-linux-#{arch}.tar.gz"

    binary "$p-linux-#{arch}/$p"
  end

  name "$title"
  desc "$desc"
  homepage "https://osc508.github.io/downloads/$p/"
end
CASK
  jq -n --indent 4 --arg p "$p" --arg v "$version" --arg base "$base" --arg desc "$desc" \
    --arg x64 "$(sum "$p-windows-amd64.zip")" --arg arm "$(sum "$p-windows-arm64.zip")" '
    def files($arch; $hash): {
      url: "\($base)/\($p)/releases/download/osc508-\($v)/\($p)-windows-\($arch).zip", hash: $hash,
      extract_dir: "\($p)-windows-\($arch)" };
    { version: $v, description: $desc, homepage: "https://osc508.github.io/downloads/\($p)/", license: "MIT",
      architecture: { "64bit": files("amd64"; $x64), arm64: files("arm64"; $arm) },
      bin: "\($p).exe" }' > "$tap/bucket/$p.json"
done
