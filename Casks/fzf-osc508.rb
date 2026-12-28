cask "fzf-osc508" do
  version "2026.12.27"
  sha256 "3246ecb98b4fec66ce9dfcb60eafd2ce2d6b82d52e4c2c43786d5308acdc9e27"

  url "https://github.com/osc508/ectoplasm/releases/download/v#{version}/fzf-osc508-macos.zip",
      verified: "github.com/osc508/ectoplasm/"
  name "fzf with OSC 508"
  desc "Fuzzy finder that describes its interface to screen readers"
  homepage "https://osc508.github.io/ectoplasm/"

  depends_on macos: :ventura

  binary "fzf/fzf", target: "fzf-osc508"
end
