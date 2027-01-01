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
- Russia Smart Routing whitelist mode is not implemented yet; the existing design document is not a functioning feature.

## Validation
The Build 10 GitHub Actions workflow runs focused tests and builds a single Universal APK. Until the run succeeds, this branch is not build-verified. A physical Android install and real VPN/server connection test are also still required.

## Upstream and licensing
SULTAN VPN is an independent branded build derived from [hiddify/hiddify-app](https://github.com/hiddify/hiddify-app), and retains the upstream GPL-3.0 licensing and notices. It is not an official Hiddify release.
