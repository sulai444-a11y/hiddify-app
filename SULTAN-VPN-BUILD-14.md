# SULTAN VPN — Build 14 plan

Build 14 is based on `sultan-vpn-build13-whitelist`. It keeps the Android application ID `com.sulvpn.two` and targets one Universal APK containing `arm64-v8a`, `armeabi-v7a` and `x86_64`.

## Release rules

- Keep the ordinary connection mode as the default.
- Keep WARP and Psiphon disabled unless the user explicitly enables them.
- Do not publish or describe an APK as device-tested until it has been installed and exercised on a physical Android device.
- Do not add a second implementation of a feature already provided by the pinned Hiddify base or Hiddify Core. Audit, test, expose missing controls and fix concrete defects instead.
- Keep Provider Allowlist Mode separate from Android per-app routing and from Restricted Network Mode.
- Do not claim that client routing can bypass an ISP block on the VPN server endpoint.

## Existing functionality found in the Build 13 source audit

| Area | Existing implementation | Build 14 work |
|---|---|---|
| Android per-app routing | `features/app_based_routing`, include/exclude modes and region-based auto-selection | Add regression coverage and verify interaction with strict allowlist / kill switch; do not duplicate the UI |
| Kill Switch | `features/kill_switch`, confirmation flow, TUN-mode enforcement, firewall integration, LAN option; widget tests already exist | Audit Android lifecycle, reconnect and network-change behavior; add regression tests for gaps and physical-device checks |
| IPv6 | `ConfigOptions.ipv6Mode`, default `IPv4 only`; leak-test feature and UI tests exist | Verify generated core config and real IPv6 leak behavior; add tests only for uncovered paths |
| DNS | Remote/direct DNS, remote-DNS-only, fake DNS and domain strategies; leak-test feature already exists | Extend routing/leak tests for allowlist and kill-switch combinations; verify on device |
| Server selection | Existing auto-selection / lowest strategy, Build 12 health-based failover, ping/speed/transfer UI and tests | Improve diagnostics and test failure/backoff; do not create a second server selector |
| Provider allowlist | Build 13 opt-in fallback `BLOCK` with restore of previous outbound | Preserve and test state restoration, explicit DIRECT/PROXY rules and DNS behavior |
| Logs and diagnostics | Existing logs page, log export/download, leak-test UI and network diagnostics | Review secret redaction, add a safe diagnostics bundle only if existing export is insufficient |
| Statistics | Existing ping, speed and transfer displays/tests | Consolidate connection/session stats only where source data exists; avoid duplicate counters |
| Restricted networks | Build 11 optional TLS fragmentation / QUIC policy; community transport types already present in the core | Verify pinned-core compatibility; no unsupported protocol toggles or promises |

## Build 14 implementation work

### 1. Security and leak protection
- Verify DNS requests cannot silently escape the intended route when the VPN, provider allowlist or kill switch is active.
- Verify IPv6 is either carried through the tunnel or safely unavailable while connected; never silently bypass the tunnel.
- Exercise kill-switch transitions: start, stop, crash/restart, sleep/wake, Wi-Fi/mobile handoff and failed reconnect.
- Ensure all destructive or lockout-prone controls explain their effect before activation.

### 2. Smart Routing and per-app routing
- Keep destination allowlisting (IP/domain and DIRECT/PROXY/BLOCK) distinct from app selection (include/exclude installed Android apps).
- Verify precedence between per-app selection, explicit route rules, provider allowlist fallback and kill-switch policy.
- Improve route diagnostics so a user can see why a destination was DIRECT, PROXY or BLOCK without exposing credentials.

### 3. Smart Connect and recovery
- Build on the existing health-check and failover implementation.
- Add bounded retry/backoff, clear connection state and last-failure diagnostics.
- Only choose endpoints and protocols already present in the user's imported profile and supported by the pinned core.
- Avoid frequent background probing that drains battery or mobile data.

### 4. Statistics, logs and profile tools
- Audit existing speed, ping, transfer, logs and network-diagnostics screens; close gaps in session totals and selected server/protocol visibility rather than duplicating existing widgets.
- Audit log download/export for secrets, keys, subscription URLs and identifying tokens; redact them from any new diagnostics bundle.
- Extend existing routing-rule import/export and add settings backup only if no safe equivalent exists; validate imported values and never export secrets by default.

### 5. Restricted-network transport audit
- Audit the pinned Hiddify Core `6.4.0+60400` and the app's actual import/config generation paths for AmneziaWG, XHTTP, MASQUE, DNSTT, MasterDNS and related transports.
- Integrate only transports supported end-to-end by the pinned core, app configuration, licensing and CI.
- Keep TLS fragmentation / QUIC behavior optional under Restricted Network Mode; do not enable it by default.
- Unsupported or unverified transports remain documented research, not visible non-functional switches.

## CI and physical-device acceptance

- Run formatting, analyzer and targeted unit/widget tests for each changed feature.
- Build one Universal APK and assert all three Android ABIs are present.
- Verify package/application ID remains `com.sulvpn.two`.
- On a physical Android device, test fresh install and update, ordinary connect/disconnect, DNS and IPv6 leak checks, per-app include/exclude, route precedence, provider allowlist on/off, kill switch, sleep/wake and Wi-Fi/mobile handoff.
- Verify WARP and Psiphon remain off by default and ordinary mode remains the default.
- Do not merge or publish until CI passes and the physical-device checklist is completed.

## Build 13 dependency

PR #9 is the parent change for this branch. Its CI passed on commit `d0bb37a0ddac4b9517f74fd43d6c64e7ba43f6cb`, producing the Build 13 Universal APK artifact. PR #9 remains draft/unmerged; physical-device installation and operator-network behavior remain unverified. Build 14 is therefore stacked on the Build 13 branch and must not be merged ahead of its parent.
