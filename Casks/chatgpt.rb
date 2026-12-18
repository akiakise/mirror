cask "chatgpt" do
  arch arm: "arm64", intel: "x64"
  livecheck_arch = on_arch_conditional intel: "-x64"

  version "26.1215.22330"
  sha256 arm:   "70ccd16fa213e0b089a6546fe4ac1e9d9d54856fcb70a239fb747f057b31b1fc",
         intel: "0e72d847c8718c77fcc68c5c7ecf828b765f2d924434d38b421dd9aa6b15676b"

  mirror_download = {
    "0e72d847c8718c77fcc68c5c7ecf828b765f2d924434d38b421dd9aa6b15676b" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1215.22330/chatgpt-26-1215-22330-macos-intel-0e72d847c8718c77-ChatGPT-darwin-x64-26.1215.22330.zip", "ChatGPT-darwin-x64-26.1215.22330.zip"],
    "70ccd16fa213e0b089a6546fe4ac1e9d9d54856fcb70a239fb747f057b31b1fc" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-chatgpt--26.1215.22330/chatgpt-26-1215-22330-macos-arm64-70ccd16fa213e0b0-ChatGPT-darwin-arm64-26.1215.22330.zip", "ChatGPT-darwin-arm64-26.1215.22330.zip"],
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
