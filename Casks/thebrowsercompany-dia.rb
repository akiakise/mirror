cask "thebrowsercompany-dia" do
  version "1.60.1,92169"
  sha256 "7c185419f0d7e15d0998632ae482b4a27abda21350d901e867e1971b085e800c"

  mirror_download = {
    "7c185419f0d7e15d0998632ae482b4a27abda21350d901e867e1971b085e800c" => ["https://gh-proxy.com/https://github.com/akiakise/mirror/releases/download/mirror-thebrowsercompany-dia--1.60.1%2C92169/thebrowsercompany-dia-1-60-1-92169-7c185419f0d7e15d-Dia-1.60.1-92169.zip", "Dia-1.60.1-92169.zip"],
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
