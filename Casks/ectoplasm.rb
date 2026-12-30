cask "ectoplasm" do
  version "2026.12.30"
  sha256 "f261a215677e8dc76544b6e1f7744f5a3afedf2358c93b47c0794c4a6cef7443"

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
