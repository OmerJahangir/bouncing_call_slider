## [2.0.1] - 2026-12-02

### Changed
- Verified on Flutter 3.50 / Dart 3.14; no code changes were needed.
- Example app now uses `material_ui` 1.12.
- Tests: silenced the deprecation notice for the intentional SDK Material
  import used to check apps that have not migrated to `material_ui`.

## [2.0.0] - 2026-10-15

### Breaking
- Migrated from the SDK's `package:flutter/material.dart` to the standalone
  [`material_ui`](https://pub.dev/packages/material_ui) package (Flutter's
  decoupled Material library), using `dart fix --code=migrate_design_widgets`.
- Minimum versions raised to Flutter `>=3.47.0` / Dart `^3.13.0`, as required
  by `material_ui`.

The public API is unchanged and exposes no Material-only types, so the widget
works in both migrated (`material_ui`) apps and apps still on the SDK Material
library.

### Added
- Screen-reader support: the slider is a single semantics node with the
  `acceptText` / `declineText` labels as custom actions, so TalkBack and
  VoiceOver users can answer or decline without dragging.
- Full Android & iOS example app (`example/`) generated from the latest Flutter
  templates (Kotlin DSL Gradle, Java 17, iOS 15) with a Material 3 theme.
- Widget tests for accept/decline, reset, semantics and unmigrated apps.
- Dartdoc on every public API member.

### Changed
- `width` now sets the minimum width of the touch area (it previously had no
  effect).
- Haptic feedback during a drag is triggered from the drag handler instead of
  inside `build()`.
- Stricter analysis options (matching `call_slider_button`).

### Fixed
- Reset-animation listener leak: every drag added another listener to the
  reset controller. A single persistent listener is now used.
- Grabbing the button while it is animating back no longer snaps it away from
  your finger.
- Removed the incorrect `>=3.0.0` Flutter constraint from 1.1.x: the widget
  uses `Color.withValues` (Flutter 3.27+), so older projects could install a
  version that failed to compile.

## [1.1.1]

### Changed
- Package now supports `Flutter 3.0.0` and all later versions.
- Ensures wider support across older Flutter 3.x projects.

## [1.1.0] - 2026-04-23

🔧 Updated for latest Android & iOS support

### 🛠️ Changed
- Broadened Dart SDK constraint to `>=3.0.0 <4.0.0` for wider compatibility
- Updated minimum Flutter version to `>=3.10.0`
- Added explicit `platforms` declaration (Android, iOS, Web, Linux, macOS, Windows)
- Added `topics` for better pub.dev discoverability
- Fixed `repository` and `issue_tracker` URLs in pubspec
- Fixed package name reference in README usage example

---

## [1.0.0] - 2025-07-01

🎉 Initial release of **Bouncing Call Slider**

### ✨ Added
- `BouncingCallSlider` widget with vertical swipe support
- Bounce animation for idle state
- Haptic feedback triggered at top/bottom bounce
- Rotation effect on bounce
- Accept and decline callbacks (`onAccept`, `onDecline`)
- Customizable text: `acceptText`, `declineText`
- Customizable icons via `acceptIcon`, `declineIcon`
- Color customizations:
  - `iconColorAccept`, `iconColorDecline`
  - `callBtnBackgroundColor`
  - `acceptTextColor`, `declineTextColor`
- Size/dimension parameters: `height`, `width`, `iconSize`, `buttonSize`
- Fully responsive and theme-friendly design
- Example app in `/example` folder
- Demo GIFs in `/screenshots` folder