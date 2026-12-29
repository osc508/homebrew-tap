cask "lazygit" do
  version "2026.12.29"

  on_macos do
    sha256 "fd3f0436cac7577f87ef727e26aa21c001390aa1a5134f887865d7ad45dc1c81"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-macos.zip"

    depends_on macos: :ventura

    binary "lazygit/lazygit"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "15446ac8563fd875b8dfb7de50514e48bc8454d79006169d3e3539f7d09206c3",
           x86_64_linux: "157b93679e303a55b7b54bf23ccc6de47e6e7a58f3e7de344a85023f2a7952f3"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-linux-#{arch}.tar.gz"

    binary "lazygit-linux-#{arch}/lazygit"
  end

  name "lazygit with OSC 508"
  desc "Git interface that describes itself to screen readers"
  homepage "https://osc508.github.io/downloads/lazygit/"
end
