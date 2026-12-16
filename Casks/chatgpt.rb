cask "chatgpt" do
  arch arm: "arm64", intel: "x64"
  livecheck_arch = on_arch_conditional intel: "-x64"

  version "26.1212.42035"
  sha256 arm:   "aa2f69b873cb77fb5923325e4d74a68b2c59fac11f445a6e9a2705bb90670052",
         intel: "c30d95fdf8203d34a04bece0f5a04bb491bc8a20a6eebed2e8fa231c8f1e4f7e"

  mirror_download = {
    "aa2f69b873cb77fb5923325e4d74a68b2c59fac11f445a6e9a2705bb90670052" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1212.42035/chatgpt-26-1212-42035-macos-arm64-aa2f69b873cb77fb-ChatGPT-darwin-arm64-26.1212.42035.zip", "ChatGPT-darwin-arm64-26.1212.42035.zip"],
    "c30d95fdf8203d34a04bece0f5a04bb491bc8a20a6eebed2e8fa231c8f1e4f7e" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1212.42035/chatgpt-26-1212-42035-macos-intel-c30d95fdf8203d34-ChatGPT-darwin-x64-26.1212.42035.zip", "ChatGPT-darwin-x64-26.1212.42035.zip"],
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
