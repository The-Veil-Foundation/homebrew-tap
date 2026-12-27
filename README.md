# Homebrew Tap for Veil

Official [Homebrew](https://brew.sh) tap for [Veil](https://veil.faustyu.xyz) — a fast, native VPN client for macOS powered by [veil-core](https://github.com/The-Veil-Foundation/veil-core).

## Install

```bash
brew tap the-veil-foundation/tap
brew install --cask veil
```

Or in a single command:

```bash
brew install --cask the-veil-foundation/tap/veil
```

Requires macOS 14 (Sonoma) or later on Apple Silicon or Intel.

## First Launch

Veil is ad-hoc signed. If macOS blocks it on first launch, allow it under **System Settings → Privacy & Security**, or remove the quarantine attribute:

```bash
xattr -dr com.apple.quarantine /Applications/Veil.app
```

## Upgrade

```bash
brew upgrade --cask veil
```

If you use TUN mode, reinstall the privileged helper from Veil's **Settings** after upgrading.

## Uninstall

```bash
brew uninstall --cask veil
```

To also remove settings, caches, and the privileged helper:

```bash
brew uninstall --cask --zap veil
```

## Links

- [Veil for macOS](https://github.com/The-Veil-Foundation/veil-macos)
- [Website](https://veil.faustyu.xyz)
- [Releases](https://github.com/The-Veil-Foundation/veil-macos/releases)
