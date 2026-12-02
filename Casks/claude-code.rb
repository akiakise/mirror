cask "claude-code" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "2.1.331"
  sha256 arm:          "4874591dc39bff1188921b82cbeb8a44e3a33b0f92c888b3d43639b9344101f7",
         intel:        "b5248771cfdcdb2907f7382b748590c976439daffb4bb1f32f2888fc12a06eba",
         arm64_linux:  "3e5afea76cf6ed53f42076d8b175c4ee3d9ab34cd9b90452da115d21ad0d5d31",
         x86_64_linux: "4c00839cf46beb2b38ec310105f2d538f7f9321fe46c636299b74bcab94626b1"

  mirror_download = {
    "3e5afea76cf6ed53f42076d8b175c4ee3d9ab34cd9b90452da115d21ad0d5d31" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.331/claude-code-2-1-331-linux-arm64-3e5afea76cf6ed53-claude", "claude"],
    "4874591dc39bff1188921b82cbeb8a44e3a33b0f92c888b3d43639b9344101f7" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.331/claude-code-2-1-331-macos-arm64-4874591dc39bff11-claude", "claude"],
    "4c00839cf46beb2b38ec310105f2d538f7f9321fe46c636299b74bcab94626b1" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.331/claude-code-2-1-331-linux-intel-4c00839cf46beb2b-claude", "claude"],
    "b5248771cfdcdb2907f7382b748590c976439daffb4bb1f32f2888fc12a06eba" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.331/claude-code-2-1-331-macos-intel-b5248771cfdcdb29-claude", "claude"],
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
