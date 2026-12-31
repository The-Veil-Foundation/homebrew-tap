cask "veil" do
  arch intel: "-x86_64"

  version "1.26.1"
  sha256 arm:   "742e966972724a747518e52a7564a334c78ca507eefcd44a8b6208b110d40080",
         intel: "5887eef3db8e446eb4eade75c1596072957be3fb1b1aad6fee1fafb44ad19477"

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
