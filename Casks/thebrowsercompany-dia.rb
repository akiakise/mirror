cask "thebrowsercompany-dia" do
  version "1.63.0,94068"
  sha256 "d14f42df9d4ec06001807d595ab797c9fafd251234096b0d3aa06b8b76997f65"

  mirror_download = {
    "d14f42df9d4ec06001807d595ab797c9fafd251234096b0d3aa06b8b76997f65" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.63.0%2C94068/thebrowsercompany-dia-1-63-0-94068-d14f42df9d4ec060-Dia-1.63.0-94068.zip", "Dia-1.63.0-94068.zip"],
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
