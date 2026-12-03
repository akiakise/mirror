cask "codex" do
  arch arm: "aarch64", intel: "x86_64"
  os macos: "apple-darwin", linux: "unknown-linux-musl"

  version "0.173.0"
  sha256 arm:          "128aac3bc103ec9bceb98245b3354d3feb064291d80ee4895753b9174ef6e13c",
         intel:        "9e8538d101268d503e3659beb38ffc77d07cae583e46cfdda7d897ca21d780c6",
         arm64_linux:  "607daed39194a57a0ce487e8dd201004c7648e2a07e7bda7d03a275f03e1a24c",
         x86_64_linux: "9ea3669c8878de6578d8ad86653362d9f06b2bc285247a15857a7f845ce13dec"

  mirror_download = {
    "128aac3bc103ec9bceb98245b3354d3feb064291d80ee4895753b9174ef6e13c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.173.0/codex-0-173-0-macos-arm64-128aac3bc103ec9b-codex-package-aarch64-apple-darwin.tar.gz", "codex-package-aarch64-apple-darwin.tar.gz"],
    "607daed39194a57a0ce487e8dd201004c7648e2a07e7bda7d03a275f03e1a24c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.173.0/codex-0-173-0-linux-arm64-607daed39194a57a-codex-package-aarch64-unknown-linux-musl.tar.gz", "codex-package-aarch64-unknown-linux-musl.tar.gz"],
    "9e8538d101268d503e3659beb38ffc77d07cae583e46cfdda7d897ca21d780c6" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.173.0/codex-0-173-0-macos-intel-9e8538d101268d50-codex-package-x86_64-apple-darwin.tar.gz", "codex-package-x86_64-apple-darwin.tar.gz"],
    "9ea3669c8878de6578d8ad86653362d9f06b2bc285247a15857a7f845ce13dec" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-codex--0.173.0/codex-0-173-0-linux-intel-9ea3669c8878de65-codex-package-x86_64-unknown-linux-musl.tar.gz", "codex-package-x86_64-unknown-linux-musl.tar.gz"],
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
