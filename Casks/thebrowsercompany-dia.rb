cask "thebrowsercompany-dia" do
  version "1.61.0,93049"
  sha256 "540942432d33fb4702b8eea47a9b2f2ae455c9e52be1d932e00cd2fbec12a93c"

  mirror_download = {
    "540942432d33fb4702b8eea47a9b2f2ae455c9e52be1d932e00cd2fbec12a93c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.61.0%2C93049/thebrowsercompany-dia-1-61-0-93049-540942432d33fb47-Dia-1.61.0-93049.zip", "Dia-1.61.0-93049.zip"],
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
