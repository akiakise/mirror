cask "chatgpt" do
  arch arm: "arm64", intel: "x64"
  livecheck_arch = on_arch_conditional intel: "-x64"

  version "26.1218.102019"
  sha256 arm:   "83c14e62bf4930b4bdc5b4c9898b6d4db389dbd9c1c976a88b4837afef9372cd",
         intel: "54162692a202708bc481ef4d525b65da935b5ae21c538a8d1f0789c5996c0fa6"

  mirror_download = {
    "54162692a202708bc481ef4d525b65da935b5ae21c538a8d1f0789c5996c0fa6" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1218.102019/chatgpt-26-1218-102019-macos-intel-54162692a202708b-ChatGPT-darwin-x64-26.1218.102019.zip", "ChatGPT-darwin-x64-26.1218.102019.zip"],
    "83c14e62bf4930b4bdc5b4c9898b6d4db389dbd9c1c976a88b4837afef9372cd" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1218.102019/chatgpt-26-1218-102019-macos-arm64-83c14e62bf4930b4-ChatGPT-darwin-arm64-26.1218.102019.zip", "ChatGPT-darwin-arm64-26.1218.102019.zip"],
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
