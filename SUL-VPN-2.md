# SULTAN VPN

SULTAN VPN is an Android-first branded build based on the upstream Hiddify app v6.3.0.

## Build target
- Android ARM64 (arm64-v8a)
- Display name: SULTAN VPN
- Application ID: com.sulvpn.two
- App version: 6.3.0 (build 60301)

## Build
The upstream Hiddify project build workflow is retained. Open **Actions → CI → Run workflow** on branch `sul-vpn-2` and select the Android APK target. The workflow's Android build requires JDK 21, Flutter 3.50.3+, Android SDK 36 and the matching Hiddify Core AAR.

## Upstream and licensing
This project is derived from [hiddify/hiddify-app](https://github.com/hiddify/hiddify-app), release v6.3.0, and retains its GPL-3.0 licensing and notices. SULTAN VPN is an independent branded build, not an official Hiddify release.

## Important
The APK has not yet been built or device-tested. A successful GitHub Actions run and an Android installation/connection test are still required.

## Product roadmap

See [SULTAN VPN Product & Engineering Improvement Plan](SUL-VPN-2-IMPROVEMENT-PLAN.md) for the source audit, prioritized reliability work, privacy requirements, Android test matrix, and release checklist.
