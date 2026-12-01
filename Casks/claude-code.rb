cask "claude-code" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "2.1.330"
  sha256 arm:          "f7c5093b9dd6560d08af28bc27b123fb55091deae3180ac39df199522da86815",
         intel:        "bbed99bb8a39bb3f94389c5c99d3d02cb75f3f983b5d1bc40b1b0d1efca84713",
         arm64_linux:  "6016f90cac783e367fb1aa97c768a2efb94a0128a5b46b70fb3d8fcbbd9dd444",
         x86_64_linux: "f390eaa0814e6a1bff74cbb47acb74cb9c89d30ced809fe0af5af00c7bfe8ebb"

  mirror_download = {
    "6016f90cac783e367fb1aa97c768a2efb94a0128a5b46b70fb3d8fcbbd9dd444" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.330/claude-code-2-1-330-linux-arm64-6016f90cac783e36-claude", "claude"],
    "bbed99bb8a39bb3f94389c5c99d3d02cb75f3f983b5d1bc40b1b0d1efca84713" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.330/claude-code-2-1-330-macos-intel-bbed99bb8a39bb3f-claude", "claude"],
    "f390eaa0814e6a1bff74cbb47acb74cb9c89d30ced809fe0af5af00c7bfe8ebb" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.330/claude-code-2-1-330-linux-intel-f390eaa0814e6a1b-claude", "claude"],
    "f7c5093b9dd6560d08af28bc27b123fb55091deae3180ac39df199522da86815" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.330/claude-code-2-1-330-macos-arm64-f7c5093b9dd6560d-claude", "claude"],
  }[sha256.to_s]
  url(mirror_download&.first || "https://downloads.claude.ai/claude-code-releases/#{version}/#{os}-#{arch}/claude")
  rename File.basename(mirror_download.first), mirror_download.last if mirror_download
  name "Claude Code"
  desc "Terminal-based AI coding assistant"
  homepage "https://claude.com/product/claude-code"

  livecheck do
    url "https://downloads.claude.ai/claude-code-releases/stable"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  conflicts_with cask: "claude-code@latest"

  binary "claude"

  zap trash: [
        "~/.cache/claude",
        "~/.claude.json*",
        "~/.config/claude",
        "~/.local/bin/claude",
        "~/.local/share/claude",
        "~/.local/state/claude",
        "~/Library/Caches/claude-cli-nodejs",
      ],
      rmdir: "~/.claude"
end
