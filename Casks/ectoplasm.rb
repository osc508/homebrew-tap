cask "ectoplasm" do
  version "2026.12.29.2"
  sha256 "0797787017e6658bcb8a0fcea5102df768c7312bc8e456f4ddda3c902e0ee0f7"

  url "https://github.com/osc508/ectoplasm/releases/download/v#{version}/Ectoplasm-macos.zip"
  name "Ectoplasm"
  desc "Terminal emulator with OSC 508 support for screen readers"
  homepage "https://osc508.github.io/downloads/ectoplasm/"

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
