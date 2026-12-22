# Codex Mobile on the official OpenCode mobile client

This fork uses `anomalyco/opencode-mobile` as the native mobile shell. The
Android app remains Kotlin + Jetpack Compose + Material 3; the iOS app remains
SwiftUI + TCA. The Codex Bridge exposes an OpenCode V2-compatible `/api/*`
surface, so the official clients keep their native transcript, reasoning, tool
grouping, approval dock, composer, media and navigation behaviour.

## Pair a computer

### Desktop plugin (recommended)

Install the Codex desktop plugin from the public marketplace repository:

```powershell
codex plugin marketplace add wen676628-cell/codex-mobile-plugin
codex plugin add codex-mobile@codex-mobile
```

Then open Codex desktop and enter `$codex-mobile-pair`. The plugin starts the
Bridge, opens a loopback pairing dashboard at `http://127.0.0.1:8788`, and
returns the current QR code and pairing links. The same one-command installer
is available from the Bridge package:

```powershell
npx -y github:wen676628-cell/codex-mobile-plugin install-plugin
```

### Terminal

Run the pairing command from any terminal (same Wi-Fi and different networks in one step):

```powershell
npx -y github:wen676628-cell/codex-mobile-plugin pair --remote --tunnel
```

The terminal and the local pairing dashboard print a QR code plus
`codexremote://pair?...` links. On the phone, scan the QR code or tap **Paste
Link** and paste the link.

### All connection routes

The pairing dashboard lists every available route with its own QR code and copy
button, and the main `codexremote://pair` link carries every reachable address as
repeated `direct` parameters, so the phone tries them in parallel and switches
without re-pairing.

- **Same Wi-Fi**: `--remote` binds the Bridge to `0.0.0.0` and lists every LAN
  IPv4 address.
- **Different networks, OpenTunnel (default)**: `pair --remote --tunnel` attaches
  the machine's OpenTunnel identity and publishes a stable
  `https://<route>.<id>.opentunnel.xyz` address that survives restarts (first
  certificate setup can take about a minute). Force it with `--opentunnel`;
  `OPENTUNNEL_API` points the SDK at a self-hosted OpenTunnel server.
- **Different networks, fallback tunnels**: if OpenTunnel is unavailable, the
  launcher tries a Cloudflare Quick Tunnel, then a Serveo SSH tunnel (Cloudflare
  429 included). Force one with `--cloudflare` / `--serveo` /
  `--tunnel-provider auto|opentunnel|cloudflare|serveo`.
- **Tailscale private network**: with Tailscale signed in on both devices, the
  Bridge automatically detects `100.64.0.0/10` addresses and adds a Tailscale
  route (Tailscale Funnel URLs also work as a public HTTPS route).
- **Alma Relay / self-hosted relay**: set `ALMA_RELAY_URL` (and
  `RELAY_REGISTRATION_KEY` if needed) or pass `--relay https://relay.example.com`.
- **Named HTTPS tunnel (Cloudflare named tunnel, ngrok, frp, Tailscale Funnel)**:
  pass `--public-url https://your-public-url` or set `BRIDGE_PUBLIC_URL`.
- **Manual connection**: username `opencode`, password = the Codex Bridge token,
  address = the Bridge URL (including `/c/<token>` for Alma Relay).

Local setup without publishing the package:

```powershell
git clone https://github.com/wen676628-cell/codex-mobile-remote.git
cd codex-mobile-remote
npm install
npm run build
node bin/codex-mobile.mjs pair --remote --tunnel
```

For a manual connection, enter:

- username: `opencode`
- password: the Codex Bridge token
- address: the Bridge URL, including `/c/<token>` when using Alma Relay

## Releases

- Android APK / iOS IPA / Simulator: [`mobile/v2.0.1`](https://github.com/wen676628-cell/codex-mobile-official/releases/tag/mobile/v2.0.1)
- Android 推荐 `CodexMobile-Android-arm64.apk`（约 39 MB，R8 release + arm64）；`CodexMobile-Android-universal.apk`（约 70 MB）用于旧设备/模拟器；`CodexMobile-Android.apk` 是 147 MB debug 包。
- Codex desktop plugin + CLI: [`v0.1.5`](https://github.com/wen676628-cell/codex-mobile-plugin/releases/tag/v0.1.5)
- Bridge + PWA + CLI: [`v0.1.0`](https://github.com/wen676628-cell/codex-mobile-remote/releases/tag/v0.1.0)

## What is adapted

- `codexremote://pair?direct=…&token=…` and
  `codexremote://pair?relay=…&token=…` decode to the existing OpenCode server
  connection model.
- HTTP(S) base paths are retained, which lets the official client use a relay
  route such as `/c/<bridge-token>`.
- The first screen keeps two side-by-side cards, **Desktop** and **Terminal**.
  They only switch the computer-side startup steps; the network routes stay
  inside the QR code and pairing link.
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
