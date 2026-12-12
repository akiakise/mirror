cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.177.3"
  sha256 arm:          "5cd7fc4752b7f9043fcbbf006ebe3bc733c7171ee5cdbf116fd43df1949b9736",
         intel:        "40db519595fe38ed193029cbb00d49234d612f4a661cb53e6678db6d4e93a389",
         arm64_linux:  "a2cc80cb84f729216d0c52304acb358cde6f0899b15306bbc81e995ecee55002",
         x86_64_linux: "385ad23ba6e5c83fecd3dba8e01f03b1aa3f86d183e0828a0e7af8699f0db850"

  mirror_download = {
    "385ad23ba6e5c83fecd3dba8e01f03b1aa3f86d183e0828a0e7af8699f0db850" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.3/codex-0-177-3-linux-intel-385ad23ba6e5c83f-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
    "40db519595fe38ed193029cbb00d49234d612f4a661cb53e6678db6d4e93a389" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.3/codex-0-177-3-macos-intel-40db519595fe38ed-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "5cd7fc4752b7f9043fcbbf006ebe3bc733c7171ee5cdbf116fd43df1949b9736" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.3/codex-0-177-3-macos-arm64-5cd7fc4752b7f904-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "a2cc80cb84f729216d0c52304acb358cde6f0899b15306bbc81e995ecee55002" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.3/codex-0-177-3-linux-arm64-a2cc80cb84f72921-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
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
