# SULTAN VPN Build 15: Rostelecom and Yota compatibility

## Priority

Build 15 prioritizes reliable connections on:
1. Rostelecom fixed broadband.
2. Yota mobile data.
3. Beeline fixed broadband remains a regression target because it was previously reported to have connection failures.

The current known symptoms from field reports include `i/o timeout`, `context deadline exceeded`, `EOF`, `network is unreachable`, and remote-DNS failures. A WARP/Psiphon profile previously connected, but with high latency (about 526 ms); that is evidence that one fallback path worked at that time, not proof that ordinary profiles or other transports work.

## Do not assume the provider from the device

Android does not expose a dependable, universal ISP identity for every Wi-Fi/mobile setup. Do not silently select a carrier preset based on SIM name, SSID, ASN, or public IP. Let the user identify the active access network when collecting a diagnostic report.

## What the current network check does and does not prove

The existing Network Check runs without the VPN and checks plain HTTP, system DNS, UDP DNS, TLS handshakes, QUIC, and IPv6 reachability. It suggests a transport class; it does not test the user's actual VPN server endpoint, authenticate a profile, or prove that a given protocol can carry traffic through the selected server.

Do not label a provider as supported based only on a successful generic network check or a successful CI build.

## Operator test matrix

For each operator, collect results on the same Android device and the same app/core build:

- Access type: Rostelecom home broadband (Wi-Fi/router) or Yota mobile data.
- Optional regression: Beeline fixed broadband.
- Whether the VPN is off during the direct network check.
- IPv4 and IPv6 availability; system DNS and UDP DNS results.
- HTTP, TLS and QUIC check results, including per-target failure detail and duration.
- For each real VPN profile: protocol/transport, endpoint reachability, connection result, time to connect, latency, and whether DNS/web traffic works after connection.
- Repeat after switching Wi-Fi/mobile data and after reconnecting; record whether the result is stable.

Never include subscription URLs, UUIDs, passwords, private keys, or full unredacted connection links in reports. Use the existing sanitized log-export path.

## Build 15 implementation rules

- Keep normal mode as the default. Any restrictive-network preset remains explicit and reversible.
- Do not force IPv6 off, change DNS, lower MTU, or block QUIC globally without evidence from the operator test matrix.
- Distinguish a failed generic probe from an unreachable VPN endpoint and from a server-side authentication/configuration failure.
- Scrub unexpected connection-failure details before showing them in the UI, including failures from the generic Network Check: target names and per-target failure details must hide profile links, hostnames, IP addresses, UUIDs, and credential-like values. Keep the original local diagnostic logs available to the existing sanitized-export flow; do not treat a redacted message as a root-cause diagnosis.
- Preserve Kill Switch behavior during retries and failover.
- Make retries bounded, cancellable, and visible; avoid rapid server-switch loops.
- Do not claim Rostelecom or Yota compatibility until the same Universal APK has been tested on those real access networks.

## Release gate

CI must pass formatting, analysis, unit tests and the single Universal APK ABI/package checks. Physical-device checks on Rostelecom and Yota are a separate required release gate; Beeline is an additional regression check when available.
