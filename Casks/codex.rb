cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.179.0"
  sha256 arm:          "f5ddaf7d46079c0129c96a7f338aaa45720dc01ff0c27354c211e7beeecc9333",
         intel:        "5010d99ff76640592280ef1a9af4b784ea7dd035baddca03894bc32892c03f61",
         arm64_linux:  "2e03124a73bd05e332fca1d82beccdcdc05890ec3629fba919aa4044bec7d179",
         x86_64_linux: "415bdd1152999b6d54c36986fb8f0b6fcf0ed6dfd1fdeab6f3137273cf1eb3cf"

  mirror_download = {
    "2e03124a73bd05e332fca1d82beccdcdc05890ec3629fba919aa4044bec7d179" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.179.0/codex-0-179-0-linux-arm64-2e03124a73bd05e3-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
    "415bdd1152999b6d54c36986fb8f0b6fcf0ed6dfd1fdeab6f3137273cf1eb3cf" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.179.0/codex-0-179-0-linux-intel-415bdd1152999b6d-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
    "5010d99ff76640592280ef1a9af4b784ea7dd035baddca03894bc32892c03f61" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.179.0/codex-0-179-0-macos-intel-5010d99ff7664059-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "f5ddaf7d46079c0129c96a7f338aaa45720dc01ff0c27354c211e7beeecc9333" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.179.0/codex-0-179-0-macos-arm64-f5ddaf7d46079c01-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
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
