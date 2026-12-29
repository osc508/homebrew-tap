cask "lazygit" do
  version "2026.12.29.1"

  on_macos do
    sha256 "07d64c9f3a1c24d0f15211cc6ea9aad0451b03662cd670e69445889d0515614b"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-macos.zip"

    depends_on macos: :ventura

    binary "lazygit/lazygit"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "6c94e9c1b0da6d77db9c1dc2207d719afd16e80423f1d90aee66fbc61d6f7a83",
           x86_64_linux: "213f414479b12d65dd4765f4799a1c85bc2930e546975852bd73a1c8da75dd8f"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-linux-#{arch}.tar.gz"

    binary "lazygit-linux-#{arch}/lazygit"
  end

  name "lazygit with OSC 508"
  desc "Git interface that describes itself to screen readers"
  homepage "https://osc508.github.io/downloads/lazygit/"
end
