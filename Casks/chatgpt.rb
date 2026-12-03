cask "chatgpt" do
  arch arm: "arm64", intel: "x64"
  livecheck_arch = on_arch_conditional intel: "-x64"

  version "26.1123.92249"
  sha256 arm:   "a67e5722b0ec0a6c8e695a4f31d65761dcf61b4009abf3ba48023b5d0893c475",
         intel: "242a564dc46d9662bc3df517796cf2d0795733dbda8451ec3439ddaf2dc4f0f5"

  mirror_download = {
    "242a564dc46d9662bc3df517796cf2d0795733dbda8451ec3439ddaf2dc4f0f5" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1123.92249/chatgpt-26-1123-92249-macos-intel-242a564dc46d9662-ChatGPT-darwin-x64-26.1123.92249.zip", "ChatGPT-darwin-x64-26.1123.92249.zip"],
    "a67e5722b0ec0a6c8e695a4f31d65761dcf61b4009abf3ba48023b5d0893c475" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1123.92249/chatgpt-26-1123-92249-macos-arm64-a67e5722b0ec0a6c-ChatGPT-darwin-arm64-26.1123.92249.zip", "ChatGPT-darwin-arm64-26.1123.92249.zip"],
  }[sha256.to_s]
  url(mirror_download&.first || "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-darwin-#{arch}-#{version}.zip")
  rename File.basename(mirror_download.first), mirror_download.last if mirror_download
  name "ChatGPT"
  desc "OpenAI's official ChatGPT desktop app"
  homepage "https://chatgpt.com/"

  livecheck do
    url "https://persistent.oaistatic.com/codex-app-prod/appcast#{livecheck_arch}.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :ventura

  app "ChatGPT.app"

  uninstall quit: "com.openai.codex"

  zap trash: [
        "/Library/Application Support/CodexComputerUseAuthorizationPlugin",
        "~/Library/Application Scripts/*.com.openai.sky.CUAService",
        "~/Library/Application Support/Codex",
        "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.openai.codex.sfl*",
        "~/Library/Application Support/com.openai.codex",
        "~/Library/Application Support/OpenAI/Codex",
        "~/Library/Caches/Codex",
        "~/Library/Caches/com.openai.codex",
        "~/Library/Caches/com.openai.sky.CUAService",
        "~/Library/Group Containers/*.com.openai.sky.CUAService",
        "~/Library/HTTPStorages/com.openai.codex",
        "~/Library/HTTPStorages/com.openai.codex.binarycookies",
        "~/Library/HTTPStorages/com.openai.sky.CUAService",
        "~/Library/HTTPStorages/com.openai.sky.CUAService.binarycookies",
        "~/Library/Logs/com.openai.codex",
        "~/Library/Preferences/com.openai.codex.plist",
        "~/Library/Preferences/com.openai.sky.CUAService.cli.plist",
        "~/Library/Preferences/com.openai.sky.CUAService.plist",
        "~/Library/Saved Application State/com.openai.codex.savedState",
      ],
      rmdir: "~/.codex"
end
