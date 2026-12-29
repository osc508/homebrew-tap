cask "fzf" do
  version "2026.12.29"

  on_macos do
    sha256 "a948f976efb271786cbe0fc68f8a1f1e829e74ec3426ee06be75341ce8e802b4"

    url "https://github.com/osc508/fzf/releases/download/osc508-#{version}/fzf-macos.zip"

    depends_on macos: :ventura

    binary "fzf/fzf"
  end
  on_linux do
    arch arm: "arm64", intel: "amd64"

    sha256 arm64_linux:  "f3cbc1915865671dd32a69213b09188b682a0e65a9ec370a9bdb1b5fcceccc2e",
           x86_64_linux: "36cf18c878a4eb97909ddd44db645984db2bcac3e53ae34936fcd0d40bc942c5"

    url "https://github.com/osc508/fzf/releases/download/osc508-#{version}/fzf-linux-#{arch}.tar.gz"

    binary "fzf-linux-#{arch}/fzf"
  end

  name "fzf with OSC 508"
  desc "Fuzzy finder that describes its interface to screen readers"
  homepage "https://osc508.github.io/downloads/fzf/"
end
