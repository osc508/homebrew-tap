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

# extras PROGRAM SOURCE FOLDER BINARY: the files that go beside the program
extras() {
  {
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
  } > "$3/README.txt"
  if [[ $1 == fzf ]]; then cp "$2/man/man1/fzf.1" "$3/$1.1"; fi
  licenses "$1" "$2" "$4" > "$3/LICENSES.txt"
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
