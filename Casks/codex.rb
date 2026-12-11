cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.177.1"
  sha256 arm:          "1a293515c27c7208504829f27ccdbdff2d67061c4d9af88f848455e9d3648d02",
         intel:        "4a0fde4cb6eba874cf718fccb4900c7648001ad51a618ba9c5e9282ea349591e",
         arm64_linux:  "0524f51c4a8a70af7d34b233fe637fb766283b6aa9803f73d4d9bbf0d8cde305",
         x86_64_linux: "adddda54e486a41e38b700771d4bb0da1a1d51cc77a2b57dbd0ebfb08f06abf3"

  mirror_download = {
    "0524f51c4a8a70af7d34b233fe637fb766283b6aa9803f73d4d9bbf0d8cde305" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.1/codex-0-177-1-linux-arm64-0524f51c4a8a70af-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
    "1a293515c27c7208504829f27ccdbdff2d67061c4d9af88f848455e9d3648d02" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.1/codex-0-177-1-macos-arm64-1a293515c27c7208-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "4a0fde4cb6eba874cf718fccb4900c7648001ad51a618ba9c5e9282ea349591e" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.1/codex-0-177-1-macos-intel-4a0fde4cb6eba874-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "adddda54e486a41e38b700771d4bb0da1a1d51cc77a2b57dbd0ebfb08f06abf3" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.1/codex-0-177-1-linux-intel-adddda54e486a41e-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
  }[sha256.to_s]
  url(mirror_download&.first || "https://github.com/openai/codex/releases/download/rust-v#{version}/codex-package-#{arch}-#{os}.tar.gz")
  rename File.basename(mirror_download.first), mirror_download.last if mirror_download
  name "Codex"
  desc "OpenAI's coding agent that runs in your terminal"
  homepage "https://github.com/openai/codex"

  livecheck do
    url :url
    regex(/^rust[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_latest
  end

  binary "bin/codex"
  generate_completions_from_executable "bin/codex", "completion"

  zap rmdir: "~/.codex"
end
