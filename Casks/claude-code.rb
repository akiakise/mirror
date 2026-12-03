cask "claude-code" do
  arch arm: "arm64", intel: "x64"
  os macos: "darwin", linux: "linux"

  version "2.1.332"
  sha256 arm:          "5b8214f8f082f3187420b27b4063b9b4f4d9412cd66ea436d6d1966ad582700f",
         intel:        "3ceb285194091d45b150561ac5d58ab5a58cddcdc6d086f883039a652c037cfa",
         arm64_linux:  "50c305fcb8912851ce774429131d94ed6f84edbe3d8d0ed7a59dade5d893acc0",
         x86_64_linux: "a2df1f41bb00250992926420d0063f89b127cb81abdd284dbefb80c50ff1d026"

  mirror_download = {
    "3ceb285194091d45b150561ac5d58ab5a58cddcdc6d086f883039a652c037cfa" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.332/claude-code-2-1-332-macos-intel-3ceb285194091d45-claude", "claude"],
    "50c305fcb8912851ce774429131d94ed6f84edbe3d8d0ed7a59dade5d893acc0" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.332/claude-code-2-1-332-linux-arm64-50c305fcb8912851-claude", "claude"],
    "5b8214f8f082f3187420b27b4063b9b4f4d9412cd66ea436d6d1966ad582700f" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.332/claude-code-2-1-332-macos-arm64-5b8214f8f082f318-claude", "claude"],
    "a2df1f41bb00250992926420d0063f89b127cb81abdd284dbefb80c50ff1d026" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-claude-code--2.1.332/claude-code-2-1-332-linux-intel-a2df1f41bb002509-claude", "claude"],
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
