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

## Build 12 — Opt-in automatic failover

- Adds an **off-by-default** preference in Auto select: when the manually selected server times out while the core is connected and the `lowest` group has a healthy server, the app can switch the main selector to that healthy choice.
- The failover reuses the app's existing connection-health model and `lowest` group selection; it does not invent or add server endpoints.
- The preference is stored locally and applies only when the user explicitly enables it. A healthy manual selection is never replaced just because another server has a lower ping.
- This is a health-check based fallback, not a guarantee of internet reachability. It does not yet test application-specific destinations or prove that every route works.
- Build 12 keeps the single Universal APK target (arm64-v8a, armeabi-v7a and x86_64). CI must pass before publishing an APK.



## Build 13 — Provider Allowlist Mode

The opt-in Provider Allowlist Mode changes the routing fallback to `BLOCK`. Traffic explicitly matched by existing routing rules continues to use the rule's configured `DIRECT` or `PROXY` outbound; unmatched traffic is blocked. Turning the mode off restores the fallback outbound that was active before enabling it.

This is a local strict-routing policy, not a way to defeat an ISP whitelist. The VPN server endpoint must already be reachable from the provider network. If the provider blocks the server IP or transport, changing client routing rules cannot make that endpoint reachable. Users must add provider-permitted destination IPs/domains as explicit routing rules before enabling the mode. DNS behavior and real-world operator allowlists require separate validation on each network.
