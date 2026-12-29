#!/bin/zsh
# Makes the Mac downloads of our forks of fzf, lazygit and OpenCode. fzf and
# lazygit are for Apple silicon and Intel in one file. OpenCode has a file for
# each, because it's so big. They're signed with a Developer ID and notarised by
# Apple, so that they run on any Mac. Run it after build.sh or
# opencode.sh, whose files have to be in out/ already. Nothing is published.
#
# Usage: ./mac.sh [--test]
#   --test  sign for this Mac only, and don't send anything to Apple
#
# Signing opens a password prompt on the Mac, so run this where somebody can
# answer it. IDENTITY and PROFILE are the signing identity and the notarytool
# profile. FZF, LAZYGIT and OSC508_GO are checkouts, as in build.sh.
# PROGRAMS picks some of them, as in PROGRAMS=opencode, which needs no checkout.
set -eu -o pipefail
cd "${0:a:h}"
source ./common.sh
mode=${1:-}
[[ -z $mode || $mode == --test ]] || { echo "unknown option: $mode" >&2; exit 2; }
identity=${IDENTITY:-"Developer ID Application: Henry Catalini Smith (VN3Q2R77A3)"}
profile=${PROFILE:-box-notary}
programs=(${=PROGRAMS:-fzf lazygit})
typeset -A src
src=(fzf "${${FZF:-../../fzf}:A}" lazygit "${${LAZYGIT:-../../lazygit}:A}")
lib=${${OSC508_GO:-../../go}:A}
out=$PWD/out
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for p in $programs; do
  if [[ $p != opencode ]]; then check_clean "$src[$p]"; check_clean "$lib"; fi
done

if [[ $mode == --test ]]; then
  sign=(codesign --force --options runtime --sign -)
else
  sign=(codesign --force --options runtime --timestamp --sign "$identity")
fi

# pack PROGRAM FOLDER ZIP [OPTION...]: signs the program in a folder with these
# extra options for codesign, zips the folder, and has Apple notarise it
pack() {
  local p=$1 dir=$2 zip=$out/$1/$3
  shift 3
  $sign "$@" --identifier io.github.osc508.$p "$dir/$p"
  codesign --verify --strict "$dir/$p"
  mkdir -p "$out/$p"
  rm -f "$zip"
  # Without these options, the zip gets extra files whose names start with ._
  ditto -c -k --norsrc --noextattr --keepParent "$dir" "$zip"
  [[ $mode != --test ]] || return 0
  # A bare program can't carry Apple's answer. macOS looks it up when the
  # program first runs.
  xcrun notarytool submit "$zip" --keychain-profile "$profile" --wait | tee "$work/$p.log"
  grep -q "status: Accepted" "$work/$p.log"
}

for p in $programs; do
  if [[ $p == opencode ]]; then
    # Bun compiles JavaScript while it runs, which macOS only allows with these
    # entitlements. They're the ones that OpenCode signs its own Mac version with.
    for arch in arm64 amd64; do
      pack $p "$out/opencode-mac/$arch/$p" $p-macos-$arch.zip --entitlements opencode.entitlements
    done
  else
    dir=$work/$p
    mkdir "$dir"
    for arch in arm64 amd64; do compile $p "$src[$p]" darwin $arch "$work/$p-$arch"; done
    extras $p "$src[$p]" "$dir" "$work/$p-arm64"
    lipo -create -output "$dir/$p" "$work/$p-arm64" "$work/$p-amd64"
    pack $p "$dir" $p-macos.zip
  fi
  checksums "$out/$p"
done
