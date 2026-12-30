# Branding

The approved SUL VPN mark is kept in `assets/branding/sul-vpn-icon.png`. Prepared outputs live
under `assets/branding/prepared/`; the source and old logo files are retained.

## Android

- `mipmap/ic_launcher` and `mipmap/ic_launcher_round` keep their names and use the five density
  variants. `ic_launcher_foreground` and `android12splash` use density-specific transparent PNGs;
  the original vector drawables remain as fallbacks. Adaptive icon mappings keep the same resource
  IDs, with a dark background matching the mark.
- `ic_banner` keeps its manifest reference. The prepared 16:9 banner is used for the legacy raster
  resource and the adaptive banner foreground.
- `splash` remains the classic splash image resource, with a transparent mark over the existing
  light/dark app surfaces. Android 12+ uses the prepared transparent mark in `android12splash`.
- The widget's `widget_hi` resource name is unchanged; density PNGs override its retained vector
  fallback. Notification `ic_stat_logo` remains white and monochrome, with transparency.

## Flutter

Flutter UI and desktop splash use `prepared/flutter/ui-mark-512.png`. `NativeSplash.precacheLogo`
decodes the same asset before the first screen. The phone-to-TV page embeds its small PNG as a data
URI so it remains self-contained; its content security policy allows only that data image.
`flutter_native_splash` points at the prepared classic and Android 12+ images.

The Android package, namespace, Kotlin and Dart identifiers, URI schemes, and VPN behavior are not
part of branding and must not change.
