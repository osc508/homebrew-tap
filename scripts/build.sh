#!/usr/bin/env bash
# Makes the Linux and Windows downloads of our forks of fzf and lazygit: an
# archive for each system and processor, and a .deb for Debian and Ubuntu.
# They end up in out/fzf and out/lazygit, and nothing is published. mac.sh makes the Mac ones.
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
rm -rf "$out"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
source ./common.sh

for dir in "${src[@]}" "$lib"; do check_clean "$dir"; done

for p in ${PROGRAMS:-fzf lazygit}; do
  name=$p
  mkdir "$out/$p"
  for target in linux/amd64 linux/arm64 windows/amd64 windows/arm64; do
    os=${target%/*} arch=${target#*/} ext=
    [[ $os == windows ]] && ext=.exe
    dir=$work/$name-$os-$arch
    mkdir "$dir"
    compile "$p" "${src[$p]}" "$os" "$arch" "$dir/$name$ext"
    extras "$p" "${src[$p]}" "$dir" "$dir/$name$ext"
    find "$dir" -exec touch -d "@$(git -C "${src[$p]}" log -1 --format=%ct)" {} +
    if [[ $os == windows ]]; then
      # Older versions of Notepad need Windows line endings.
      sed -i 's/$/\r/' "$dir"/*.txt
      (cd "$work" && zip -qrX "$out/$p/$name-$os-$arch.zip" "$name-$os-$arch")
      continue
    fi
    tar -C "$work" --sort=name --owner=0 --group=0 --numeric-owner -czf "$out/$p/$name-$os-$arch.tar.gz" "$name-$os-$arch"

    deb=$work/deb-$name-$arch
    install -Dm755 "$dir/$name" "$deb/usr/bin/$name"
    install -Dm644 "$dir/LICENSES.txt" "$deb/usr/share/doc/$name-osc508/copyright"
    install -Dm644 "$dir/README.txt" "$deb/usr/share/doc/$name-osc508/README.txt"
    if [[ -f $dir/$name.1 ]]; then
      install -Dm644 "$dir/$name.1" "$deb/usr/share/man/man1/$name.1"
      gzip -9n "$deb/usr/share/man/man1/$name.1"
    fi
    mkdir "$deb/DEBIAN"
    {
      # apt has its own fzf and lazygit, so the package needs another name. It
      # takes their place, because both put the same command in /usr/bin.
      echo "Package: $name-osc508"
      echo "Version: $version"
      echo "Architecture: $arch"
      echo "Maintainer: OSC 508 <https://github.com/osc508>"
      echo "Homepage: https://osc508.github.io"
      echo "Section: utils"
      echo "Priority: optional"
      echo "Installed-Size: $(du -sk "$deb/usr" | cut -f1)"
      [[ $p == lazygit ]] && echo "Depends: git"
      echo "Provides: $name"
      echo "Conflicts: $name"
      echo "Replaces: $name"
      echo "Description: $(summary "$p")"
      echo " An experimental build of $p that describes its interface to screen"
      echo " readers, in terminals that support OSC 508. It takes the place of $p."
    } > "$deb/DEBIAN/control"
    dpkg-deb --root-owner-group -b "$deb" "$out/$p/$name-linux-$arch.deb" > /dev/null
  done
  checksums "$out/$p"
done
