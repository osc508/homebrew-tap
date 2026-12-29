#!/usr/bin/env bash
# Makes the Linux and Windows downloads of our forks of fzf and lazygit: an
# archive for each system and processor, and a .deb for Debian and Ubuntu.
# They end up in out/fzf and out/lazygit, and nothing is published. mac.sh makes the Mac ones,
# and opencode.sh does the same for OpenCode.
#
# Usage: ./build.sh VERSION      VERSION is a date, such as 2026.12.28
#
# FZF, LAZYGIT and OSC508_GO are checkouts of github.com/osc508/fzf, lazygit
# and go. fzf's go.mod expects the last one beside it, in a folder called go.
# PROGRAMS picks one of them, as in PROGRAMS=fzf.
# Needs Linux with Go, jq, zip and dpkg-deb.
set -euo pipefail
cd "$(dirname "$0")"
version=${1:?usage: ./build.sh VERSION}
declare -A src=([fzf]=$(realpath "${FZF:-../../fzf}") [lazygit]=$(realpath "${LAZYGIT:-../../lazygit}"))
lib=$(realpath "${OSC508_GO:-../../go}")
out=$PWD/out
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source ./common.sh

for dir in "${src[@]}" "$lib"; do check_clean "$dir"; done

for p in ${PROGRAMS:-fzf lazygit}; do
  name=$p
  rm -rf "$out/$p"
  mkdir -p "$out/$p"
  for target in linux/amd64 linux/arm64 windows/amd64 windows/arm64; do
    os=${target%/*} arch=${target#*/} ext=
    [[ $os == windows ]] && ext=.exe
    dir=$work/$name-$os-$arch
    mkdir "$dir"
    compile "$p" "${src[$p]}" "$os" "$arch" "$dir/$name$ext"
    extras "$p" "${src[$p]}" "$dir" "$dir/$name$ext"
    archive "$p" "$version" "$os" "$arch" "$dir" "$(git -C "${src[$p]}" log -1 --format=%ct)"
  done
  checksums "$out/$p"
done
