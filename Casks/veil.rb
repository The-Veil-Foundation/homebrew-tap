cask "veil" do
  arch intel: "-x86_64"

  version "1.25.0"
  sha256 arm:   "a33abc7e69756673d72c3b334e0aac323b7680abff8cf5645cf3318807af26d0",
         intel: "37a7bb991b5ad2abc1704bd2e2ae8b770f9564b0b1d56f21cc1991ff44b13503"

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
