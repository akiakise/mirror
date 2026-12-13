cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.177.4"
  sha256 arm:          "3bde8796924a26ba7a424aca76c739634bad495517d605b712dbf0a1c565c32c",
         intel:        "2e2ab7331ff23b58c2cb3a16d9e8b63ffdafe67f206b81b8f82702b06551f18b",
         arm64_linux:  "708fa553af00bb0ced3695b4d461517a27274aa95bb0d4431061e71f962c0f94",
         x86_64_linux: "5723c51c71532ed4b14f842a1378b1662ec893164613f639aa61a6bdb13248e9"

  mirror_download = {
    "2e2ab7331ff23b58c2cb3a16d9e8b63ffdafe67f206b81b8f82702b06551f18b" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.4/codex-0-177-4-macos-intel-2e2ab7331ff23b58-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "3bde8796924a26ba7a424aca76c739634bad495517d605b712dbf0a1c565c32c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.4/codex-0-177-4-macos-arm64-3bde8796924a26ba-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "5723c51c71532ed4b14f842a1378b1662ec893164613f639aa61a6bdb13248e9" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.4/codex-0-177-4-linux-intel-5723c51c71532ed4-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
    "708fa553af00bb0ced3695b4d461517a27274aa95bb0d4431061e71f962c0f94" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.177.4/codex-0-177-4-linux-arm64-708fa553af00bb0c-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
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
