cask "fzf" do
  version "2026.12.28"

  on_macos do
    sha256 "7a2949896db755fa3f4a739d7618ca03d12f1dfe2b6ed4acd12237a8eae00064"

    url "https://github.com/osc508/fzf/releases/download/osc508-#{version}/fzf-macos.zip"

    depends_on macos: :ventura

    binary "fzf/fzf"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "87431bc388ba56b70a62730385148f4e6d022eaf19935d29ba1bba96b5e5a8cd",
           x86_64_linux: "1f968b7ac3a0a650f2a36dd319d03c255e467a5d81aa0b704775c035daeba092"

    url "https://github.com/osc508/fzf/releases/download/osc508-#{version}/fzf-linux-#{arch}.tar.gz"

    binary "fzf-linux-#{arch}/fzf"
  end

  name "fzf with OSC 508"
  desc "Fuzzy finder that describes its interface to screen readers"
  homepage "https://osc508.github.io/downloads/fzf/"
end
