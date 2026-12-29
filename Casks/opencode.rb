cask "opencode" do
  version "2026.12.29"

  on_macos do
    arch arm: "arm64", intel: "amd64"

    sha256 arm:   "7b7f86f7ba0b5d9d3f9d204024cd3e725f2bc4f67cb0e7fa6fcbab6e62bde622",
           intel: "157e7b256a7a33a765886bc9aaacdbf6f70d80b1a67ec1f39525a74f135c26e0"

    url "https://github.com/osc508/opencode/releases/download/osc508-#{version}/opencode-macos-#{arch}.zip"

    depends_on macos: :ventura

    binary "opencode/opencode"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "12be0a363f028510c62e4b8724ca9535411095667593589465d0be014cacd6b1",
           x86_64_linux: "1ef532675bea802dce3ec6e1fa86da5b0ecda0990b1d879e6e60effbea80832a"

    url "https://github.com/osc508/opencode/releases/download/osc508-#{version}/opencode-linux-#{arch}.tar.gz"

    binary "opencode-linux-#{arch}/opencode"
  end

  name "OpenCode with OSC 508"
  desc "AI coding agent that describes its interface to screen readers"
  homepage "https://osc508.github.io/downloads/opencode/"
end
