# SULTAN VPN

SULTAN VPN is an Android-first branded VPN client based on Hiddify 6.4.0.

## Android build target
- Display name: SULTAN VPN
- Package/application ID: `com.sulvpn.two` (kept stable for upgrade compatibility)
- App version: 6.4.0+60400
- Matching Hiddify Core: 6.4.0
- Delivery target: one Universal APK containing `arm64-v8a`, `armeabi-v7a`, and `x86_64`

## Build 10 status
- Android app name, activity labels, widget labels, notification channel, phone-import page header and package description use SULTAN VPN.
- The SUL-style mark is retained for now; a visual identity redesign is not part of this naming change.
- App source and Hiddify Core pins are aligned to 6.4.0; the Android build workflow must verify the matching Core AAR.
- Russia Smart Routing is implemented as an opt-in preset in Routing settings. It applies separate built-in LAN DIRECT, Russia-inside PROXY, Russia-outside DIRECT, RU Standard DIRECT and Hiddify Russia DIRECT rules, with PROXY as the unmatched-traffic fallback. Automated and real-device validation are still pending.

## Validation
The Build 10 GitHub Actions workflow runs focused tests and builds a single Universal APK. Until the run succeeds, this branch is not build-verified. A physical Android install and real VPN/server connection test are also still required.

## Upstream and licensing
SULTAN VPN is an independent branded build derived from [hiddify/hiddify-app](https://github.com/hiddify/hiddify-app), and retains the upstream GPL-3.0 licensing and notices. It is not an official Hiddify release.

## Russia Smart Routing (opt-in)

The Routing settings page now includes a **Russia Smart Routing** preset. After confirmation it arranges separate rules in this order:

1. LAN/private networks — DIRECT.
2. ITDog `russia_inside.srs` — PROXY (blocked resources and selected services that need a non-Russian exit).
3. ITDog `russia_outside.srs` — DIRECT.
4. RU Standard `ru-standard.singbox.srs` — DIRECT.
5. Hiddify Geo `geosite-ru.srs` and `geoip-ru.srs` — DIRECT.
6. Unmatched traffic — PROXY fallback.

The PROXY exception is deliberately above the broader Russian DIRECT rules. The preset moves its rules above existing custom rules; users can subsequently reorder or disable rules manually. The lists are remote, community-maintained data and may be incomplete or change.

### Rule-set sources checked for this build

- ITDog `allow-domains`: release `2026-12-28_19-20` (published 2026-12-28). SHA-256: `russia_inside.srs` = `b14105d17273ed6084334bf6fa1a781a5e95d66c2fff1f345c4cd8fe1836dc7b`; `russia_outside.srs` = `792f961204ca9bd7d7438888e77ab673dc82ebfce82662267cb8181bf04d2a30`. The repository does not declare a license in GitHub metadata; the app references the remote files and does not bundle them.
- `kyoresuas/ru-direct`: MIT licensed. Manifest generation time checked: `2026-12-31T10:04:00Z`. SHA-256 for `ru-standard.singbox.srs`: `648b4d06403e2d53732b8d111c0a02ecc5bc1e30f4082268a28801a33da66a25`.
- Hiddify Geo: `country/geosite-ru.srs` and `country/geoip-ru.srs` from the upstream `rule-set` branch.

The app delegates remote rule-set downloading and caching to Hiddify Core. The app does not currently implement a separate checksum/rollback manager for these community lists; real-world routing tests are still required.


## Build 11 — Restricted Network Mode

- Adds an opt-in **Restricted Network Mode** preset. It enables TLS fragmentation for supported TCP/TLS outbounds and blocks QUIC, while saving and restoring the user's previous values when the preset is switched off.
- Adds a shortcut to the existing network diagnostics.
- Adds a consent-gated Psiphon Multi-CDN fallback profile maintained by the upstream community. Its availability is network-dependent and Psiphon connections are TCP-only.
- TLS padding is intentionally not enabled: in the pinned Hiddify Core 6.4.0 source, the padding application branch is disabled. The UI does not claim that padding is active.
- This first implementation is a manual compatibility preset. It does not automatically detect provider allowlists, discover new server transports, or guarantee access when a provider permits only specific IP addresses.
- Shadowsocks remains a supported imported proxy type, but TLS fragmentation does not apply to ordinary Shadowsocks connections. A working Shadowsocks endpoint is required to validate that protocol end-to-end.
