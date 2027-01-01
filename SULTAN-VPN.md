# SULTAN VPN

SULTAN VPN is an Android-first branded VPN client based on Hiddify. The current Build 10 branding branch still uses the verified 6.3.0 app/Core pairing; the 6.4.0 port is a separate, coordinated upgrade task.

## Android build target
- Display name: SULTAN VPN
- Package/application ID: `com.sulvpn.two` (kept stable for upgrade compatibility)
- Current source version on this branch: 6.3.0+60302
- Delivery target: one Universal APK containing `arm64-v8a`, `armeabi-v7a`, and `x86_64`

## Build 10 status
- Android app name, activity labels, widget labels, notification channel, phone-import page header and package description use SULTAN VPN.
- The SUL-style mark is retained for now; a visual identity redesign is not part of this naming change.
- Hiddify Core remains pinned to 6.3.0 until the 6.4.0 source and matching Core API/AAR can be upgraded and tested together.
- Russia Smart Routing whitelist mode is not implemented yet; the existing plan is not a functioning feature.

## Validation
A GitHub Actions workflow is being added for focused tests and a single Universal APK. Until that run succeeds, this branch is not build-verified. A physical Android install and real VPN/server connection test are also still required.

## Upstream and licensing
SULTAN VPN is an independent branded build derived from [hiddify/hiddify-app](https://github.com/hiddify/hiddify-app), and retains the upstream GPL-3.0 licensing and notices. It is not an official Hiddify release.
