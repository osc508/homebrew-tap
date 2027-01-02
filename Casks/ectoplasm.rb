cask "ectoplasm" do
  version "2027.1.2"
  sha256 "4ceda86dafab6b1fa225ebbc15dabf64191bd8da1ad48d1d15d45405b99da9f2"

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
