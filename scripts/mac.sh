#!/bin/zsh
# Makes the Mac downloads of our forks of fzf and lazygit, for Apple silicon
# and Intel in one file. They're signed with a Developer ID and notarised by
# Apple, so that they run on any Mac. Run it after build.sh, whose files have
# to be in out/ already. Nothing is published.
#
# Usage: ./mac.sh [--test]
#   --test  sign for this Mac only, and don't send anything to Apple
#
# Signing opens a password prompt on the Mac, so run this where somebody can
# answer it. IDENTITY and PROFILE are the signing identity and the notarytool
# profile. FZF, LAZYGIT and OSC508_GO are checkouts, and
# PROGRAMS picks one program, as in build.sh.
set -eu -o pipefail
cd "${0:a:h}"
source ./common.sh
mode=${1:-}
[[ -z $mode || $mode == --test ]] || { echo "unknown option: $mode" >&2; exit 2; }
identity=${IDENTITY:-"Developer ID Application: Henry Catalini Smith (VN3Q2R77A3)"}
profile=${PROFILE:-box-notary}
typeset -A src
src=(fzf "${${FZF:-../../fzf}:A}" lazygit "${${LAZYGIT:-../../lazygit}:A}")
lib=${${OSC508_GO:-../../go}:A}
out=$PWD/out
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for dir in $src "$lib"; do check_clean "$dir"; done

if [[ $mode == --test ]]; then
  sign=(codesign --force --options runtime --sign -)
else
  sign=(codesign --force --options runtime --timestamp --sign "$identity")
fi

for p in ${=PROGRAMS:-fzf lazygit}; do
  dir=$work/$p
  mkdir "$dir"
  for arch in arm64 amd64; do compile $p "$src[$p]" darwin $arch "$work/$p-$arch"; done
  extras $p "$src[$p]" "$dir" "$work/$p-arm64"
  lipo -create -output "$dir/$p" "$work/$p-arm64" "$work/$p-amd64"
  $sign --identifier io.github.osc508.$p "$dir/$p"
  codesign --verify --strict "$dir/$p"
  mkdir -p "$out/$p"
  zip=$out/$p/$p-macos.zip
  rm -f "$zip"
  # Without these options, the zip gets extra files whose names start with ._
  ditto -c -k --norsrc --noextattr --keepParent "$dir" "$zip"
  if [[ $mode != --test ]]; then
    # A bare program can't carry Apple's answer. macOS looks it up when the
    # program first runs.
    xcrun notarytool submit "$zip" --keychain-profile "$profile" --wait | tee "$work/$p.log"
    grep -q "status: Accepted" "$work/$p.log"
  fi
  checksums "$out/$p"
done
