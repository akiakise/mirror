cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.178.0"
  sha256 arm:          "a039520624ee9051173c11d88c46a3623d8820e17315176586573b2d3b651f8a",
         intel:        "6350e06b4d66e6a93bd88eb47db88a8f2081a325a67d3a76763513c8431d1870",
         arm64_linux:  "bff839b7a3e92e73b3258f3edf5c518ce2c14d25541430f1e74f8bbb2fcaeb5c",
         x86_64_linux: "493626d618ba486c9322d273f475d28ab55d45301c4827f148b702a39377a84d"

  mirror_download = {
    "493626d618ba486c9322d273f475d28ab55d45301c4827f148b702a39377a84d" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.178.0/codex-0-178-0-linux-intel-493626d618ba486c-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
    "6350e06b4d66e6a93bd88eb47db88a8f2081a325a67d3a76763513c8431d1870" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.178.0/codex-0-178-0-macos-intel-6350e06b4d66e6a9-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "a039520624ee9051173c11d88c46a3623d8820e17315176586573b2d3b651f8a" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.178.0/codex-0-178-0-macos-arm64-a039520624ee9051-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "bff839b7a3e92e73b3258f3edf5c518ce2c14d25541430f1e74f8bbb2fcaeb5c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.178.0/codex-0-178-0-linux-arm64-bff839b7a3e92e73-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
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
