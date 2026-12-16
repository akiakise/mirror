cask "thebrowsercompany-dia" do
  version "1.62.1,93741"
  sha256 "9eae57600a58ea4b4ad8297b893eb0d87cda6672011e461a63d6a6738af1cec5"

  mirror_download = {
    "9eae57600a58ea4b4ad8297b893eb0d87cda6672011e461a63d6a6738af1cec5" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.62.1%2C93741/thebrowsercompany-dia-1-62-1-93741-9eae57600a58ea4b-Dia-1.62.1-93741.zip", "Dia-1.62.1-93741.zip"],
  }[sha256.to_s]
  url(mirror_download&.first || "https://releases.diabrowser.com/release/Dia-#{version.tr(",", "-")}.zip")
  rename File.basename(mirror_download.first), mirror_download.last if mirror_download
  name "Dia"
  desc "Web browser"
  homepage "https://www.diabrowser.com/"

  livecheck do
    url "https://releases.diabrowser.com/BoostBrowser-updates.xml"
    strategy :sparkle
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Dia.app"

  zap trash: [
    "~/Library/Application Support/Dia",
    "~/Library/Caches/company.thebrowser.dia",
    "~/Library/Caches/Dia",
    "~/Library/HttpStorages/company.thebrowser.dia",
    "~/Library/HttpStorages/company.thebrowser.dia.binarycookies",
    "~/Library/Preferences/company.thebrowser.dia.plist",
  ]
end
