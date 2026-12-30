# OSC 508 packages

Homebrew and Scoop packages of programs for trying
[OSC 508](https://osc508.github.io) with a screen reader. The
[Downloads page](https://osc508.github.io/downloads/) explains how to install
each one.

With [Homebrew](https://brew.sh), on macOS:

```sh
brew install --cask osc508/tap/ectoplasm osc508/tap/fzf osc508/tap/lazygit osc508/tap/opencode
```

With Homebrew, on Linux, where Ectoplasm has
[its own packages](https://osc508.github.io/downloads/ectoplasm/#linux):

```sh
brew install --cask osc508/tap/fzf osc508/tap/lazygit osc508/tap/opencode
```

With [Scoop](https://scoop.sh), on Windows:

```sh
scoop bucket add osc508 https://github.com/osc508/homebrew-tap
scoop install osc508/ectoplasm osc508/fzf osc508/lazygit osc508/opencode
```

- `ectoplasm` is [Ectoplasm](https://osc508.github.io/downloads/ectoplasm/), a
  Ghostty fork with OSC 508 patched in. Homebrew only has it for macOS.
- `fzf` is [our version of fzf](https://osc508.github.io/downloads/fzf/), to try
  in it. It takes the place of the normal fzf.
- `lazygit` is [our version of lazygit](https://osc508.github.io/downloads/lazygit/).
  It takes the place of the normal lazygit.
- `opencode` is [our version of OpenCode](https://osc508.github.io/downloads/opencode/).
  It takes the place of the normal OpenCode.

## Making a release

The files are in the releases of our forks of
[fzf](https://github.com/osc508/fzf),
[lazygit](https://github.com/osc508/lazygit) and
[OpenCode](https://github.com/osc508/opencode). To make a new one, with its date
as the version:

1. On Linux, run `scripts/build.sh 2026.12.28`. That makes the Linux and Windows
   files in `scripts/out`. For OpenCode, run `scripts/opencode.sh` instead, with
   the same version, and put `PROGRAMS=opencode` in front of the other two
   scripts. It also makes Mac programs that still have to be signed.
2. Copy that folder to a Mac and run `scripts/mac.sh` there. It signs the Mac
   files, sends them to Apple to be notarised, and lists all the checksums.
3. Run `scripts/packages.sh 2026.12.28`, which updates `Casks` and `bucket`.
4. In the fork, publish the files as a release with the tag `osc508-2026.12.28`.
   Tags that start with a `v` would set off the program's own release workflow.
5. Commit and push this repository.

Do this when the original program fixes a security problem, too.

Ectoplasm is released from [its own
repository](https://github.com/osc508/ectoplasm/blob/main/DEVELOPMENT.md#making-a-release).
After a release, run `scripts/ectoplasm.sh`, which updates its cask and its Scoop
manifest, then commit and push.
