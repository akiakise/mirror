cask "chatgpt" do
  arch arm: "arm64", intel: "x64"
  livecheck_arch = on_arch_conditional intel: "-x64"

  version "26.1212.32238"
  sha256 arm:   "54780ce75b1cd2ed86891b67bcb59ca0351122580beea4dc45ab193c3c5fd6c8",
         intel: "b65cf13fe48e5b93b9dd7ec3a7378e5b01be3bb672033ed0680bf245e09dbead"

  mirror_download = {
    "54780ce75b1cd2ed86891b67bcb59ca0351122580beea4dc45ab193c3c5fd6c8" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1212.32238/chatgpt-26-1212-32238-macos-arm64-54780ce75b1cd2ed-ChatGPT-darwin-arm64-26.1212.32238.zip", "ChatGPT-darwin-arm64-26.1212.32238.zip"],
    "b65cf13fe48e5b93b9dd7ec3a7378e5b01be3bb672033ed0680bf245e09dbead" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1212.32238/chatgpt-26-1212-32238-macos-intel-b65cf13fe48e5b93-ChatGPT-darwin-x64-26.1212.32238.zip", "ChatGPT-darwin-x64-26.1212.32238.zip"],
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
