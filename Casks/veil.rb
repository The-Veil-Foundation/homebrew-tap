cask "veil" do
  arch intel: "-x86_64"

  version "1.26.2"
  sha256 arm:   "6b953177da866850d323b9b08f0220eccab587c3fd42f19b95e2f4c1f2ec998d",
         intel: "2a3208865d0c61a8952e31707c037e5c1fc29f7e452fa177523ff5ca04af853c"

  url "https://github.com/The-Veil-Foundation/veil-macos/releases/download/v#{version}/Veil#{arch}.app.zip"
  name "Veil"
  desc "Native VPN client powered by veil-core"
  homepage "https://veil.faustyu.xyz/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :sonoma

  app "Veil.app"

  uninstall quit: "org.veil.app"

  zap launchctl: "org.veil.app.helper",
      delete:    [
        "/Library/Application Support/Veil",
        "/Library/LaunchDaemons/org.veil.app.helper.plist",
      ],
      trash:     [
        "~/Library/Application Support/XrayClient",
        "~/Library/Caches/org.veil.app",
        "~/Library/Containers/org.veil.app.widgets",
        "~/Library/Preferences/org.veil.app.plist",
        "~/Library/Saved Application State/org.veil.app.savedState",
      ]

  caveats <<~EOS
    Veil is ad-hoc signed. If macOS blocks it on first launch, allow it in:
      System Settings → Privacy & Security
    or run:
      xattr -dr com.apple.quarantine "#{appdir}/Veil.app"

    If you use TUN mode, reinstall the privileged helper from Veil's Settings after upgrading.
  EOS
end
