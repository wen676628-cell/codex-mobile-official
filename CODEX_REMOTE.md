# Codex Mobile on the official OpenCode mobile client

This fork uses `anomalyco/opencode-mobile` as the native mobile shell. The
Android app remains Kotlin + Jetpack Compose + Material 3; the iOS app remains
SwiftUI + TCA. The Codex Bridge exposes an OpenCode V2-compatible `/api/*`
surface, so the official clients keep their native transcript, reasoning, tool
grouping, approval dock, composer, media and navigation behaviour.


## Install

- **Android:** download `CodexMobile-Android.apk` from the Codex Mobile prerelease. It is the CI debug-signed build with application ID `dev.ayan.codexmobile` and installs directly after allowing unknown sources.
- **iOS:** download `CodexMobile-unsigned.ipa` for signing with your own Apple ID/team (for example Sideloadly or AltStore), or `CodexMobile-Simulator.zip` for a macOS iOS Simulator. The published IPA is intentionally unsigned; it is not an App Store/TestFlight build.

## Pair a computer

On the computer, open a terminal in `codex-mobile-remote`:

```powershell
npm install
npm run dev:bridge:lan
```

Use `npm run dev:bridge:tunnel` when the phone and computer are on different
networks (`cloudflared` must be installed).

Then scan the QR code printed by the Bridge, or paste its
`codexremote://pair?...` link. For a manual connection, enter:

- username: `opencode`
- password: the Codex Bridge token
- address: the Bridge URL, including `/c/<token>` when using Alma Relay


The QR code is a `codexremote://pair?...` link. Relay links use
`codexremote://pair?v=1&relay=https%3A%2F%2Frelay.example&token=<token>`.

## Build and verification

- `.github/workflows/ios-fork.yml` builds the simulator Debug app and unsigned
  device Release app on the `xcode-27` runner, then packages the IPA and
  Simulator zip.
- `.github/workflows/ios-codex-tests.yml` runs the focused pairing-link and
  endpoint request tests on an iPhone 17 simulator.
- The artifact checks verify `CFBundleDisplayName = Codex Mobile`, the
  `codexremote` URL scheme, the executable, the app icon, and absence of a code
  signature in the unsigned IPA.

## What is adapted

- `codexremote://pair?direct=…&token=…` and
  `codexremote://pair?relay=…&token=…` decode to the existing OpenCode server
  connection model.
- HTTP(S) base paths are retained, which lets the official client use a relay
  route such as `/c/<bridge-token>`.
- Default onboarding copy explains how to start the Bridge, including the
  same-Wi-Fi and any-network paths.
- The Android package is `dev.ayan.codexmobile`, the name is Codex Mobile, and
  the launcher/splash icon is the cloud-terminal mark supplied for this fork.
- The iOS source accepts the same `codexremote://pair` links, preserves relay
  base paths, exposes `codexremote` as a URL scheme and uses the Codex Mobile
  display name and onboarding copy. iOS archives require macOS/Xcode.

The upstream MIT license and source attribution remain in `LICENSE` and the
repository history. Original OpenCode pairing links and servers continue to
work.

## Codex Bridge coverage

The Bridge compatibility layer currently covers connection probing, projects,
workspaces, session list/create/read/rename, transcript history, model and
reasoning-effort selection, prompts, interrupt, pending permissions, SSE
streaming, approvals and session execution state. Codex-specific features that
have no official-client action yet return a clear unsupported response instead
of silently doing nothing.
