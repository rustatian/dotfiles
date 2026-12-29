---
name: app-resizability
description: Adapt UIKit and SwiftUI apps for resizable and multi-window scenes, Stage Manager, split screen, and foldable displays. Replaces UIScreen.main, interfaceOrientation, userInterfaceIdiom, layout guides, and AppDelegate window state.
---

# App Resizability API Reference

## Project Prerequisites (`Info.plist` and Build Settings)

Check read-only before changing code when working on an app project (do not auto-edit these keys):

| Check | Requirement / Impact |
| --- | --- |
| Launch screen (`TN3208`) | Must declare `UILaunchScreen`, `UILaunchScreens`, `UILaunchStoryboardName`, `UILaunchStoryboards`, or `INFOPLIST_KEY_UILaunchScreen_Generation`. iOS 27 rejects uploads without one (`ITMS-90870`). |
| iPad orientations | `UISupportedInterfaceOrientations~ipad` (or `UISupportedInterfaceOrientations` when absent) should include all four orientations. |
| Full-screen opt-out (`TN3192`) | iOS 27 ignores `UIRequiresFullScreen` and resizes anyway. Do not delete `UIRequiresFullScreen` or add `UIRequiresFullScreenIgnoredStartingWithVersion` without user direction. |

## API Replacements

| Legacy API | Replacement |
| --- | --- |
| `UIScreen.main.scale` / `[UIScreen mainScreen].scale` (SwiftUI `View`) | `@Environment(\.displayScale) private var displayScale` |
| `UIScreen.main.scale` (UIView / UIViewController, used inline) | `self.traitCollection.displayScale` |
| `UIScreen.main.scale` (cached in layer, ivar, constraint, or image) | `self.traitCollection.displayScale` plus `registerForTraitChanges([UITraitDisplayScale.self])` |
| `UIScreen.main.bounds` (UIView / UIViewController) | `view.bounds`, `windowScene.effectiveGeometry.coordinateSpace.bounds`, or `GeometryReader` (SwiftUI) |
| `UIScreen.main` in non-view helpers / static methods / free functions | Add `traitCollection: UITraitCollection` parameter and update callers directly |
| `interfaceOrientation` / `UIDevice.current.orientation` | `horizontalSizeClass` / `verticalSizeClass`, `windowScene.effectiveGeometry.systemFrame` / `interfaceOrientation`, and `windowScene(_:didUpdateEffectiveGeometry:)` |
| `userInterfaceIdiom` / `UI_USER_INTERFACE_IDIOM()` | Size classes for layout; `self.traitCollection.userInterfaceIdiom` only when device idiom is genuinely required |
| `topLayoutGuide` / `bottomLayoutGuide` / hardcoded inset constants | `safeAreaLayoutGuide` / `safeAreaInsets` (handle asymmetric and dynamically changing left/right/top/bottom insets) |
| `UIApplicationDelegate` `window` ownership | `UIWindowSceneDelegate` (`UISceneDelegate`) with `UIApplicationSceneManifest` |

## Invalidation and Shim Rules

- Prefer `registerForTraitChanges([UITraitDisplayScale.self])` (ObjC: `registerForTraitChanges:@[UITraitDisplayScale.class] withHandler:`) over deprecated `traitCollectionDidChange:` (iOS 17+).
- Skip `registerForTraitChanges` inside `layoutSubviews`, `draw(_:)`, `updateConstraints`, and `viewIsAppearing(_:)` because UIKit calls them automatically on trait changes.
- Never walk global shared state (`UIApplication.shared`, `UIDevice.current`, `UIScreen.main`) to obtain traits or window sizes.
- Pass `traitCollection: UITraitCollection` directly and update all internal/private callers. Add a deprecated forwarding overload only when an external public cross-module API contract requires backwards compatibility.
- Keep replacements dynamic (never hardcode scale or bounds literals) and preserve existing `#available`, `respondsToSelector:`, and nil guards.
