cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.180.0"
  sha256 arm:          "5f97f7d00c22de7823bfd2da5561a0f76c444749b7b0917fd6ffaa33831934b1",
         intel:        "e3f772f590c2faf3bfee44c96b3c24f6491cc5b142356a32a567110afede27de",
         arm64_linux:  "bb96fb69894e0047233cb116a231cb14048c48245dd3a78cc4133925e5c580d8",
         x86_64_linux: "2cb8bcc392ab7d5a18e767bbd7350fbd88d499ada25d6ba7baaf33dc10b70cb2"

  mirror_download = {
    "2cb8bcc392ab7d5a18e767bbd7350fbd88d499ada25d6ba7baaf33dc10b70cb2" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.180.0/codex-0-180-0-linux-intel-2cb8bcc392ab7d5a-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
    "5f97f7d00c22de7823bfd2da5561a0f76c444749b7b0917fd6ffaa33831934b1" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.180.0/codex-0-180-0-macos-arm64-5f97f7d00c22de78-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "bb96fb69894e0047233cb116a231cb14048c48245dd3a78cc4133925e5c580d8" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.180.0/codex-0-180-0-linux-arm64-bb96fb69894e0047-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
    "e3f772f590c2faf3bfee44c96b3c24f6491cc5b142356a32a567110afede27de" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.180.0/codex-0-180-0-macos-intel-e3f772f590c2faf3-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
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
