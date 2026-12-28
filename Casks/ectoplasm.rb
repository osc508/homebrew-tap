cask "ectoplasm" do
  version "2026.12.27"
  sha256 "c9d0eed04a7e12a93a1b2c01d4cd171737451d7150ae855a7aae839b714e4a15"

  url "https://github.com/osc508/ectoplasm/releases/download/v#{version}/Ectoplasm-macos.zip",
      verified: "github.com/osc508/ectoplasm/"
  name "Ectoplasm"
  desc "Terminal emulator with OSC 508 support for screen readers"
  homepage "https://osc508.github.io/ectoplasm/"

  depends_on macos: :ventura

  app "Ectoplasm.app"

  zap trash: [
    "~/.config/ectoplasm",
    "~/Library/Application Support/io.github.osc508.ectoplasm",
    "~/Library/Caches/io.github.osc508.ectoplasm",
    "~/Library/Preferences/io.github.osc508.ectoplasm.plist",
    "~/Library/Saved Application State/io.github.osc508.ectoplasm.savedState",
  ]
end
