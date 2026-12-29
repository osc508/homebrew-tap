# What build.sh and mac.sh share. It also runs in the old bash of macOS.

# Go writes go.work.sum itself when it builds lazygit.
check_clean() {
  [[ -z $(git -C "$1" status --porcelain -- . ':!go.work.sum') ]] || { echo "$1 has changes that aren't committed" >&2; exit 1; }
}

# checksums FOLDER: lists those of a release's files, in the release itself
checksums() {
  (cd "$1" && rm -f SHA256SUMS.txt && shasum -a 256 -- * > SHA256SUMS.txt && cat SHA256SUMS.txt)
}

summary() {
  case $1 in
    fzf) echo "Fuzzy finder, with OSC 508 for screen readers" ;;
    lazygit) echo "Terminal interface for Git, with OSC 508 for screen readers" ;;
    opencode) echo "AI coding agent, with OSC 508 for screen readers" ;;
  esac
}

# compile PROGRAM SOURCE OS ARCH FILE
compile() {
  local commit flags
  commit=$(git -C "$2" rev-parse --short=8 HEAD)
  case $1 in
    fzf) flags="-X 'main.revision=osc508 $commit'" ;;
    # lazygit offers to replace itself with the official version if it can tell
    # which release it's based on. This version has no release number in it, so
    # it doesn't look for updates.
    lazygit) flags="-X main.version=osc508-$commit -X main.commit=$commit" ;;
  esac
  echo "Building $1 for $3 $4" >&2
  (cd "$2" && CGO_ENABLED=0 GOOS=$3 GOARCH=$4 go build -trimpath -ldflags "-s -w $flags" -o "$5" .)
}

# readme PROGRAM SOURCE
readme() {
  echo "$1 with OSC 508"
  echo
  echo "$(summary "$1")."
  echo
  echo "This is an experimental build of $1 by the OSC 508 project. It isn't"
  echo "affiliated with or supported by the $1 project, so please report problems"
  echo "to us: https://github.com/orgs/osc508/discussions"
  echo
  echo "It describes its interface to screen readers in terminals that support"
  echo "OSC 508, such as Ectoplasm. In other terminals it works like $1."
  echo "It doesn't update itself."
  echo
  echo "How to install and use it: https://osc508.github.io/downloads/$1/"
  echo "Source: https://github.com/osc508/$1/tree/$(git -C "$2" rev-parse HEAD)"
}

# extras PROGRAM SOURCE FOLDER BINARY: the files that go beside the program
extras() {
  readme "$1" "$2" > "$3/README.txt"
  if [[ $1 == fzf ]]; then cp "$2/man/man1/fzf.1" "$3/$1.1"; fi
  licenses "$1" "$2" "$4" > "$3/LICENSES.txt"
}

# archive PROGRAM VERSION OS ARCH FOLDER TIME: packs a folder with a program in
# it as a .zip for Windows, or as a .tar.gz and a .deb for Linux, in out/PROGRAM.
# TIME is the date that the files get, in seconds.
archive() {
  local name=$1 os=$3 arch=$4 dir=$5 deb depends=
  find "$dir" -exec touch -d "@$6" {} +
  if [[ $os == windows ]]; then
    # Older versions of Notepad need Windows line endings.
    sed -i 's/$/\r/' "$dir"/*.txt
    (cd "$(dirname "$dir")" && zip -qrX "$out/$name/$name-$os-$arch.zip" "$(basename "$dir")")
    return
  fi
  tar -C "$(dirname "$dir")" --sort=name --owner=0 --group=0 --numeric-owner -czf "$out/$name/$name-$os-$arch.tar.gz" "$(basename "$dir")"

  deb=$work/deb-$name-$arch
  install -Dm755 "$dir/$name" "$deb/usr/bin/$name"
  install -Dm644 "$dir/LICENSES.txt" "$deb/usr/share/doc/$name-osc508/copyright"
  install -Dm644 "$dir/README.txt" "$deb/usr/share/doc/$name-osc508/README.txt"
  if [[ -f $dir/$name.1 ]]; then
    install -Dm644 "$dir/$name.1" "$deb/usr/share/man/man1/$name.1"
    gzip -9n "$deb/usr/share/man/man1/$name.1"
  fi
  mkdir "$deb/DEBIAN"
  case $name in
    lazygit) depends=git ;;
    opencode) depends="libc6, git" ;;
  esac
  {
    # Other packages with these programs exist, so ours needs another name. It
    # takes their place, because both put the same command in /usr/bin.
    echo "Package: $name-osc508"
    echo "Version: $2"
    echo "Architecture: $arch"
    echo "Maintainer: OSC 508 <https://github.com/osc508>"
    echo "Homepage: https://osc508.github.io"
    echo "Section: utils"
    echo "Priority: optional"
    echo "Installed-Size: $(du -sk "$deb/usr" | cut -f1)"
    [[ -n $depends ]] && echo "Depends: $depends"
    echo "Provides: $name"
    echo "Conflicts: $name"
    echo "Replaces: $name"
    echo "Description: $(summary "$name")"
    echo " An experimental build of $name that describes its interface to screen"
    echo " readers, in terminals that support OSC 508. It takes the place of $name."
  } > "$deb/DEBIAN/control"
  dpkg-deb --root-owner-group -b "$deb" "$out/$name/$name-linux-$arch.deb" > /dev/null
}

# The licence of the program, of Go, and of every library that's in the binary
licenses() {
  local module version dir file
  echo "$1"; echo; cat "$2/LICENSE"
  printf '\n\n----- Go -----\n\n'; cat "$(go env GOROOT)/LICENSE"
  go version -m "$3" | awk '$1 == "dep" { print $2, $3 }' | while read -r module version; do
    if [[ $version == v0.0.0 ]]; then
      dir=$(cd "$2" && go list -mod=mod -m -f '{{.Dir}}' "$module")
    else
      dir=$(cd / && go mod download -json "$module@$version" | jq -r .Dir)
    fi
    file=$(find "$dir" -maxdepth 1 -type f \( -iname 'licen[sc]e*' -o -iname 'copying*' \) | sort)
    [[ -n $file ]] || { echo "$module has no licence file" >&2; exit 1; }
    printf '\n\n----- %s %s -----\n\n' "$module" "$version"
    echo "$file" | while read -r f; do cat "$f"; done
    find "$dir" -maxdepth 1 -type f -iname 'notice*' -exec cat {} +
  done
}
