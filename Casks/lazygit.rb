cask "lazygit" do
  version "2026.12.29.2"

  on_macos do
    sha256 "d55a50a30942e20c0d2181fb804f4373e2ff26625a9ccc287ba5db389be8854f"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-macos.zip"

    depends_on macos: :ventura

    binary "lazygit/lazygit"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "36c57c1eb0d7dc2fb723bf3260426e4e6d1e74c7844aacae47f00344bb9e41a4",
           x86_64_linux: "b1b5d7f9897d398f3be194f80eb5eb6dea0df8e57d9f2960fed47703428a96fa"

    url "https://github.com/osc508/lazygit/releases/download/osc508-#{version}/lazygit-linux-#{arch}.tar.gz"

    binary "lazygit-linux-#{arch}/lazygit"
  end

  name "lazygit with OSC 508"
  desc "Git interface that describes itself to screen readers"
  homepage "https://osc508.github.io/downloads/lazygit/"
end
