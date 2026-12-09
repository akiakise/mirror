cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.175.0"
  sha256 arm:          "b945d88aa513c6eaa7bb8cacf8e81622e87653e72b205babacd8962362000915",
         intel:        "a90885a085ac952293f87ce98e521948bf9cdb2482e003a76bc64a862e67932c",
         arm64_linux:  "6eae104bf6fe9db0ab2549bd24153433e3cd85072a8f9a608de4071d49992c98",
         x86_64_linux: "b9ee41b79c26c8317001828fc6dd4ea30b38c8b191ec53ae8d56bf3148672281"

  mirror_download = {
    "6eae104bf6fe9db0ab2549bd24153433e3cd85072a8f9a608de4071d49992c98" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.175.0/codex-0-175-0-linux-arm64-6eae104bf6fe9db0-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
    "a90885a085ac952293f87ce98e521948bf9cdb2482e003a76bc64a862e67932c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.175.0/codex-0-175-0-macos-intel-a90885a085ac9522-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "b945d88aa513c6eaa7bb8cacf8e81622e87653e72b205babacd8962362000915" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.175.0/codex-0-175-0-macos-arm64-b945d88aa513c6ea-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "b9ee41b79c26c8317001828fc6dd4ea30b38c8b191ec53ae8d56bf3148672281" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.175.0/codex-0-175-0-linux-intel-b9ee41b79c26c831-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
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
