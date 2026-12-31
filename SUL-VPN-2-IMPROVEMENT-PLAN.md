# SUL VPN 2 — Product & Engineering Improvement Plan

## Executive direction

Position SUL VPN 2 around one promise: **one-tap connection, honest connection status, and safe recovery when a route fails.** Do not compete on the number of protocol labels or the raw number of public servers. The strongest differentiator is reliable end-to-end connectivity, explained clearly and measured honestly.

This plan is based on a source-tree inspection of branch `sul-vpn-2` (Hiddify v6.3.0). It is an engineering audit, not a claim that every feature has been device-tested.

## 1. What already exists — reuse, don't duplicate

| Capability found in source | Existing location | Recommendation |
|---|---|---|
| Connection-path health model, including degraded state and fastest fallback | `lib/features/proxy/model/connection_health.dart` | Make this the source of truth for home-screen status and recovery UI. |
| Delay measurement and auto-selection goals | `lib/features/proxy/active/active_proxy_delay_indicator.dart`, `lib/features/settings/overview/sections/auto_select_page.dart` | Improve explanation and safe defaults; keep real speed tests opt-in. |
| Per-app routing | `lib/features/app_based_routing/` | Surface it during onboarding and make exclusions easier to find. |
| Kill switch | `lib/features/kill_switch/` and Android VPN service | Verify effective OS state; distinguish Android always-on VPN from desktop firewall semantics. |
| IP/DNS/WebRTC leak testing | `lib/features/leak_test/` | Reuse it, explain test limits, and show which checks could not run. |
| Network diagnostics | `lib/features/network_check/` | Add a user-initiated, privacy-filtered support report. |
| Android widgets and Quick Settings tile | Android manifest and `lib/features/platform_specific/` | Ensure all labels/icons are SUL-branded and test real interactions. |
| Boot/replacement reconnect hooks | Android `BootReceiver.kt` | Test reboot/update behavior and OEM battery restrictions. |
| Profile/subscription management | `lib/features/profile/` | Add clear source/provenance labels; do not silently trust public feeds. |

The branch already has a substantial feature set inherited from Hiddify. The work should focus on product integration, reliability, safety, and QA rather than rebuilding these systems.

## 2. P0 — Make connection status truthful

The app must distinguish:
1. Connecting
2. Tunnel established
3. Checking end-to-end traffic
4. Connected and traffic verified
5. Degraded route (core is up, selected outbound is failing)
6. No usable route
7. Recovery in progress

Never show a fully healthy green state merely because the core process is alive. Use the existing `ConnectionHealth` model and a cancellable, rate-limited reachability check. Do not rely on a single hard-coded test endpoint.

**Acceptance:** a "connected" success requires an end-to-end check; stale state is cleared on disconnect/network change; tests cover DNS failure, route failure, dead selected proxy, and core-only connectivity.

## 3. P0 — Safe automatic recovery

Implement a bounded recovery controller:
- Detect repeated/meaningful failure, not one transient timeout.
- Re-test the selected outbound.
- If the user selected a server manually, offer the existing automatic/fastest group as fallback. Switch automatically only after explicit opt-in.
- Re-check real traffic after fallback.
- Use exponential backoff with jitter and a maximum retry count.
- Cancel on disconnect, profile change, or a newer network transition.
- Explain what happened and let the user return to manual selection.

**Acceptance:** no infinite retry loops, no surprise manual-server override, no reconnect after user disconnects, and recovery outcome is visible.

## 4. P1 — Trust and privacy

### Profile provenance
For each profile/feed show its source, import date, last update, and last health check. Label user-provided, operator-provided, and public third-party sources separately. Public community configs must be opt-in, individually removable, and clearly marked as untrusted. A server responding to a ping is not proof that its operator is safe.

### Leak-test honesty
Show IPv4/IPv6, DNS, and WebRTC/STUN observations with the test source and timestamp. Distinguish "test could not run" from "leak detected". A passed test is not a guarantee of anonymity.

### Kill-switch accuracy
Show the actual platform state. Never claim protection if Android or the core has not confirmed the effective state. Explain platform limitations.

### Diagnostics privacy
Generate reports locally and show a preview before sharing. Include app/core/OS versions, reason codes, and sanitized test outcomes. Exclude subscription URLs/tokens, proxy credentials, private keys, DNS query names, browsing history, packet contents, and full IP addresses by default. If remote crash reporting exists, disclose it and scrub secrets.

## 5. P1 — Better first-run and home screen

### First run
- Explain what a VPN protects and what it does not.
- Request Android VPN permission only when the user starts connecting.
- Default to automatic selection but preserve manual control.
- Explain optional speed-test data consumption before enabling.
- Offer diagnostics only when useful.

### Home screen
- One primary connect/disconnect action.
- Clear state: tunnel vs verified internet.
- Selected profile/server and last-check timestamp.
- Delay only when measured; speed only when actually measured.
- One secondary Diagnose action when degraded.
- No fabricated throughput, location, or security status.

## 6. P2 — Performance and release quality

Measure cold start, time-to-first-traffic, reconnect time, unexpected disconnects, memory, battery drain, and crash-free sessions. Adapt periodic checks to app activity and network state. Keep speed tests opt-in and byte-limited. Test low-memory devices and aggressive OEM battery management.

### Android test matrix
- Android 10, 12, 13, 14, 15, and current supported release.
- Pixel/AOSP plus at least two OEM families.
- Physical ARM64 device for VPN tests; emulator only for UI/non-VPN tests.
- Wi-Fi↔cellular, captive portal, airplane mode, reboot and app update.
- IPv4-only, IPv6-only, dual-stack.
- Healthy/dead server, high latency, DNS failure, route failure.
- Manual and automatic selection; kill switch on/off.

Automated tests should cover connection-health mapping, retry/backoff cancellation, log/report redaction, duplicate profile handling, and APK metadata.

## 7. CI and distribution hardening

For each build:
- Build ARM64 and universal APK as separate artifacts when both are needed.
- Verify package ID `com.sulvpn.two`, version, label, and supported ABI.
- Verify APK signature and record signer certificate fingerprint.
- Generate SHA-256 checksum and a build manifest.
- Keep signing keys in protected GitHub secrets; never commit keystores/passwords.
- Retain logs and test reports.
- Do not call a build "release-ready" until it installs and makes a real connection on a physical device.
- Preserve GPL-3.0 notices and provide corresponding source as required when distributing binaries.
- Publish an accurate privacy policy, support contact, and Google Play VPN/Data Safety declarations.

## 8. Success metrics

Use local tests or privacy-preserving aggregates:
- Connection success rate
- Median and p95 time-to-first-traffic
- Recovery success rate
- Unexpected disconnects per active hour
- DNS/IP leak-test outcomes by OS/network class
- Crash-free sessions
- Battery consumption per active hour
- Support incidents per 1,000 active users

Do not optimize for server count, protocol count, or peak speed-test number alone.

## 9. Explicit non-goals

- No hidden traffic/DNS-history collection.
- No silent aggregation of anonymous public proxy feeds.
- No guarantee that free public servers are safe or reliable.
- No aggressive background probing that drains battery/data.
- No automatic override of a manual choice without consent.
- No unsupported claims such as "100% anonymous" or "untraceable".

## Recommended implementation order

| Milestone | Work | Definition of done |
|---|---|---|
| M0 | Build verification: ABI, package, version, signature, checksum | CI artifact verified; physical-device install smoke test |
| M1 | Honest connection state using existing `ConnectionHealth` | Tunnel-up is never confused with working internet |
| M2 | Bounded recovery with explicit user preference | Failure tests pass; no loops or surprise server changes |
| M3 | Sanitized support report | Preview and redaction tests; no secrets in output |
| M4 | Profile provenance and third-party feed controls | Every feed has visible source and removal control |
| M5 | SUL branding, onboarding, accessibility, localization | Verified on real Android devices and screen sizes |
| M6 | Independent security review and store readiness | Findings triaged; public claims match evidence |

## Immediate next step

Start with M0 and M1. First make the current APK verifiable, then inspect the existing connection-health UI and wire its degraded/fastest-fallback states into a clear SUL-branded recovery experience. This delivers the largest reliability improvement while reusing the code already present in this fork.
