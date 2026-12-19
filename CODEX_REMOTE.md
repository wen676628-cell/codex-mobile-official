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
npx -y github:wen676628-cell/codex-mobile-remote install-plugin
```

### Terminal

Run the pairing command from any terminal:

```powershell
npx -y github:wen676628-cell/codex-mobile-remote pair --remote
```

The terminal and the local pairing dashboard print a QR code plus
`codexremote://pair?...` links. On the phone, scan the QR code or open **Add
Server Manually** and paste the link.

### All connection routes

- **Same Wi-Fi**: the default `--remote` mode binds the Bridge to `0.0.0.0` and
  lists every LAN IPv4 address.
- **Different networks**: run `npx -y github:wen676628-cell/codex-mobile-remote pair --remote --tunnel`
  (requires `cloudflared`), or select Tunnel in the desktop plugin pairing flow.
- **Alma Relay / permanent HTTPS**: configure `ALMA_RELAY_URL` or
  `BRIDGE_PUBLIC_URL` before starting pairing; the dashboard then shows the
  Relay/public pairing link as the primary QR code.
- **Manual connection**: username `opencode`, password = the Codex Bridge token,
  address = the Bridge URL (including `/c/<token>` for Alma Relay).

Local setup without publishing the package:

```powershell
git clone https://github.com/wen676628-cell/codex-mobile-remote.git
cd codex-mobile-remote
npm install
npm run build
node bin/codex-mobile.mjs pair --remote
```

For a manual connection, enter:

- username: `opencode`
- password: the Codex Bridge token
- address: the Bridge URL, including `/c/<token>` when using Alma Relay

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
