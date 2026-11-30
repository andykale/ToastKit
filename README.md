# ToastKit

![iOS](https://img.shields.io/badge/iOS-17%2B-blue)
![Swift](https://img.shields.io/badge/Swift-6-orange)
![SPM](https://img.shields.io/badge/SPM-Compatible-brightgreen)
![License](https://img.shields.io/badge/license-MIT-lightgray)

Small, friendly toasts for SwiftUI that always show **above everything**: sheets,
full-screen covers, popovers and alerts included.

- An icon, a short message, an optional action button (like **Undo**) and a close button
- A spinner for work in progress that turns into the result in place
- Swipe down to close; 44 pt touch targets
- VoiceOver: toasts are announced and stay up until closed, so their buttons can be reached
- One toast at a time, each with its own timer (an old timer never hides a newer toast)
- Each window scene gets its own toasts (iPad multi-window, iPhone Duo)
- Optional haptics
- No dependencies, Swift 6 strict concurrency, iOS 17+

## Why a separate window?

A toast drawn as an `.overlay` or in a `ZStack` lives inside your view hierarchy. Sheets,
covers, popovers and alerts are presented by UIKit *above* that whole hierarchy, so they
cover it, whatever its `zIndex`. ToastKit draws toasts in their own see-through `UIWindow`
at a level above alerts, attached to your window scene. Only the toast itself takes
touches; everywhere else, touches fall through to your app. It never becomes the key
window, so it doesn't take the keyboard, and it leaves the status bar and rotation to your
app.

## Installation

In Xcode: **File ▸ Add Package Dependencies…** and enter
`https://github.com/andykale/ToastKit.git`.

## Usage

### 1. Add a host once, at the root of each scene

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .toastHost()
        }
    }
}
```

The toast window doesn't see `.tint` set inside your app. It uses your asset catalog's
AccentColor, or pass one: `.toastHost(tint: .purple)`.

### 2a. Show toasts from anywhere

`toastHost()` puts a `ToastCenter` in the environment, and it reaches sheets too.

```swift
struct ContentView: View {
    @Environment(ToastCenter.self) private var toasts

    var body: some View {
        Button("Save") {
            toasts.show(.success("Saved to Photos"))
        }
    }
}
```

Ready-made kinds: `.success`, `.warning`, `.error`, `.info` (each with its own icon, and
for the first three a haptic), and `.progress`. Or build a `Toast` yourself:

```swift
toasts.show(Toast(
    icon: .symbol("trash"),
    message: "Deleted page \(number)",
    action: .undo { restorePage() },
    duration: .seconds(5)
))
```

Work in progress, then the result, in the same toast (matching `id`s update it in place):

```swift
toasts.show(.progress("Making your video…", id: "export"))
// later
toasts.show(Toast(id: "export", icon: .success, message: "Saved to Photos", feedback: .success))
```

`toasts.dismiss()` or `toasts.dismiss(id:)` hide it in code.

### 2b. Or drive a toast from your own state

```swift
@State private var deletedPage: Int?

var body: some View {
    PageList(onDelete: { deletedPage = $0 })
        .toast(deletedPage.map { page in
            Toast(
                id: page,
                icon: .symbol("trash"),
                message: "Deleted page \(page)",
                action: .undo { restore(page) },
                onDismiss: { deletedPage = nil }
            )
        })
}
```

A new `id` shows a new toast; `nil` dismisses it.

### From a model object

Make the center yourself and hand it to both:

```swift
@State private var toasts = ToastCenter()

ContentView(model: Model(toasts: toasts))
    .toastHost(toasts)
```

Use one center per scene: a center passed to two scenes shows its toast in both.

### Behaviour

- `duration: nil` keeps a toast up until it's closed or replaced. With VoiceOver on, every
  toast stays up until closed.
- `canClose: false` hides the close button and swipe (for work in progress).
- A new toast replaces the current one. `onDismiss` runs once, however it went away.

## Migrating from ToastKit 1

| ToastKit 1 | ToastKit 2 |
|---|---|
| `@StateObject var toastManager = ToastManager()` + `.environmentObject(toastManager)` + `ToastOverlay()` | `.toastHost()` on the root view |
| `@EnvironmentObject var toastManager: ToastManager` | `@Environment(ToastCenter.self) private var toasts` |
| `toastManager.show("Done", type: .success)` | `toasts.show(.success("Done"))` |
| `toastManager.show("Hi", type: .info, duration: 5)` | `toasts.show(.info("Hi", duration: .seconds(5)))` |
| `toastManager.showPersistent("Working…")` | `toasts.show(.progress("Working…", id: "work"))`, or any toast with `duration: nil` |
| `haptic: false` | Haptics come from `feedback:`; `.info` and plain toasts have none |
| `theme: .solidBG` | One style |

## Demo

`Demo/ToastKitDemo` shows every kind, Undo, progress, and toasts over a sheet, a
full-screen cover and an alert.

## License

MIT. See [LICENSE](LICENSE).
