cask "veil" do
  arch intel: "-x86_64"

  version "1.26.0"
  sha256 arm:   "61c71e2f1ec883b7aa15984a9fb5c0e99e8f39b27636387061a747bd8c561176",
         intel: "025e5ea894786496a39098187cc0734482fc4df80881345cd4dc93f41bd09113"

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
