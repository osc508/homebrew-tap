cask "ectoplasm" do
  version "2026.12.31"
  sha256 "9367549b7d2c37343fa7c04f93d742feda6d3ab9d2022b58fed246b166c05a13"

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
