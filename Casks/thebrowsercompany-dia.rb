cask "thebrowsercompany-dia" do
  version "1.62.0,93607"
  sha256 "bf5dbeaf08327ee951a8f2078094c96fec4dacdf561377fb65b1bbc64c612373"

  mirror_download = {
    "bf5dbeaf08327ee951a8f2078094c96fec4dacdf561377fb65b1bbc64c612373" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.62.0%2C93607/thebrowsercompany-dia-1-62-0-93607-bf5dbeaf08327ee9-Dia-1.62.0-93607.zip", "Dia-1.62.0-93607.zip"],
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
