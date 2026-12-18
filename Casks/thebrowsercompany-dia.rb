cask "thebrowsercompany-dia" do
  version "1.62.2,93918"
  sha256 "5571f287963588eb3d67099422c11de9dbb9e187276061ba07bbf86720c9c2ed"

  mirror_download = {
    "5571f287963588eb3d67099422c11de9dbb9e187276061ba07bbf86720c9c2ed" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.62.2%2C93918/thebrowsercompany-dia-1-62-2-93918-5571f287963588eb-Dia-1.62.2-93918.zip", "Dia-1.62.2-93918.zip"],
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
