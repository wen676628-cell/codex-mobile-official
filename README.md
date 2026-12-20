# OpenCode Mobile

> **This is the Codex Mobile fork.** The native Android/iOS clients are wired to
> Codex Bridge and pair with the desktop plugin over OpenTunnel, Cloudflare,
> Serveo, relay or Tailscale.
>
> - Download: [`mobile/v2.0.1`](https://github.com/wen676628-cell/codex-mobile-official/releases/tag/mobile/v2.0.1) (Android APK / unsigned iOS IPA / Simulator)
> - Setup guide: [`CODEX_REMOTE.md`](CODEX_REMOTE.md)
> - Desktop plugin: [`codex-mobile-plugin v0.1.5`](https://github.com/wen676628-cell/codex-mobile-plugin/releases/tag/v0.1.5)
> - Bridge: [`codex-mobile-remote v0.1.0`](https://github.com/wen676628-cell/codex-mobile-remote/releases/tag/v0.1.0)


The OpenCode apps for iOS and Android, the notification relay, and the packages they share.

| Folder | What | Stack |
| --- | --- | --- |
| [ios/](ios/) | OpenCode for iOS | SwiftUI, TCA, Tuist-style `Project.swift` |
| [android/](android/) | OpenCode for Android | Kotlin, Jetpack Compose, Gradle |
| [relay/](relay/) | Notify relay: completion callbacks to APNs and FCM | Cloudflare Worker, Bun |
| [packages/voice-logs/](packages/voice-logs/) | Developer voice log sink | TypeScript, Worker |

## Branches and releases

Every change merges to `dev`. Each project ships on its own, from the workflows in
`.github/workflows`: the apps release from `dev` and are tagged `ios/v*` and `android/v*`. The relay
deploys its dev stage from `dev`, and the live relay when `production` is fast-forwarded from `dev`.
