cask "visual-studio-code" do
  arch arm: "darwin-arm64", intel: "darwin"

  on_big_sur :or_older do
    version "1.106.3"
    sha256 arm:   "35dd438808dde1dd1f65490ffe7713ed64102324c0809efbec0b4eb2809b218b",
           intel: "c41872149a205f3a3be3e5d3a8f04920407a0762531e607f78dc93f4d4813cda"

    livecheck do
      skip "Legacy version"
    end
  end
  on_monterey :or_newer do
    version "1.150.0"
    sha256 arm:   "31a90ddefe68a95eb6164aa6e34e9fcbf565ca0fd500f9135fc85629ff1a8a33",
           intel: "ab9e4fff1b9c211697b417c034197f929c1ea05395919dbf06e76b9730a20669"

    livecheck do
      url "https://update.code.visualstudio.com/api/update/#{arch}/stable/latest"
      strategy :json do |json|
        json["productVersion"]
      end
    end
  end

  mirror_download = {
    "31a90ddefe68a95eb6164aa6e34e9fcbf565ca0fd500f9135fc85629ff1a8a33" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-visual-studio-code--1.150.0/visual-studio-code-1-150-0-macos-arm64-31a90ddefe68a95e-stable", "stable"],
    "35dd438808dde1dd1f65490ffe7713ed64102324c0809efbec0b4eb2809b218b" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-visual-studio-code--1.150.0/visual-studio-code-1-150-0-macos-arm64-35dd438808dde1dd-stable", "stable"],
    "ab9e4fff1b9c211697b417c034197f929c1ea05395919dbf06e76b9730a20669" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-visual-studio-code--1.150.0/visual-studio-code-1-150-0-macos-intel-ab9e4fff1b9c2116-stable", "stable"],
    "c41872149a205f3a3be3e5d3a8f04920407a0762531e607f78dc93f4d4813cda" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-visual-studio-code--1.150.0/visual-studio-code-1-150-0-macos-intel-c41872149a205f3a-stable", "stable"],
  }[sha256.to_s]
  url(mirror_download&.first || "https://update.code.visualstudio.com/#{version}/#{arch}/stable")
  rename File.basename(mirror_download.first), mirror_download.last if mirror_download
  name "Microsoft Visual Studio Code"
  name "VS Code"
  desc "Open-source code editor"
  homepage "https://code.visualstudio.com/"

  auto_updates true
  depends_on :macos

  app "Visual Studio Code.app"
  binary "#{appdir}/Visual Studio Code.app/Contents/Resources/app/bin/code"
  binary "#{appdir}/Visual Studio Code.app/Contents/Resources/app/bin/code-tunnel"

  uninstall launchctl: "com.microsoft.VSCode.ShipIt",
            quit:      "com.microsoft.VSCode"

  zap trash: [
    "~/.vscode",
    "~/Library/Application Support/Code",
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.microsoft.vscode.sfl*",
    "~/Library/Caches/com.microsoft.VSCode",
    "~/Library/Caches/com.microsoft.VSCode.ShipIt",
    "~/Library/HTTPStorages/com.microsoft.VSCode",
    "~/Library/Preferences/ByHost/com.microsoft.VSCode.ShipIt.*.plist",
    "~/Library/Preferences/com.microsoft.VSCode.helper.plist",
    "~/Library/Preferences/com.microsoft.VSCode.plist",
    "~/Library/Saved Application State/com.microsoft.VSCode.savedState",
  ]
end
