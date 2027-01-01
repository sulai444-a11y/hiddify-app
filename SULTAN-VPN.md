The app delegates remote rule-set downloading and caching to Hiddify Core. The app does not currently implement a separate checksum/rollback manager for these community lists; real-world routing tests are still required.


## Build 11 — Restricted Network Mode

- Adds an opt-in **Restricted Network Mode** preset. It enables TLS fragmentation for supported TCP/TLS outbounds and blocks QUIC, while saving and restoring the user's previous values when the preset is switched off.
- Adds a shortcut to the existing network diagnostics.
- Adds a consent-gated Psiphon Multi-CDN fallback profile maintained by the upstream community. Its availability is network-dependent and Psiphon connections are TCP-only.
- TLS padding is intentionally not enabled: in the pinned Hiddify Core 6.4.0 source, the padding application branch is disabled. The UI does not claim that padding is active.
- This first implementation is a manual compatibility preset. It does not automatically detect provider allowlists, discover new server transports, or guarantee access when a provider permits only specific IP addresses.
- Shadowsocks remains a supported imported proxy type, but TLS fragmentation does not apply to ordinary Shadowsocks connections. A working Shadowsocks endpoint is required to validate that protocol end-to-end.

## Protocol compatibility checks

The app's proxy-type model now explicitly recognizes **AnyTLS** in addition to the existing VLESS, VMess, Trojan, Hysteria/Hysteria2, TUIC, ShadowTLS, Naive, Shadowsocks, WireGuard/AmneziaWG, SSH, Mieru, Juicity and ShadowQUIC types. Build 11 CI checks the model's type recognition for these entries.

This is a UI/model recognition check, not proof that every profile format imports correctly or that a server can be reached. VLESS Reality and Vision are settings/flow within VLESS, not independent proxy types. Actual import and generated-core-config tests, followed by connection tests against real user-provided servers, are still required before describing each protocol as fully validated. The pinned app core remains 6.4.0; do not infer support from the latest upstream sing-box documentation alone. The model also recognizes Snell and TrustTunnel as types exposed by the core.
