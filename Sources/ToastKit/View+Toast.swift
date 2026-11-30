import os
import SwiftUI

extension View {
    /// Shows toasts above everything in this window scene, sheets and alerts included. Put it
    /// once on the root view of each `WindowGroup`; it gives that scene its own `ToastCenter`
    /// in the environment.
    ///
    /// - Parameter tint: The colour of action buttons. The toast window doesn't see `.tint`
    ///   set inside your app, so pass it here (the asset catalog's AccentColor is used if nil).
    public func toastHost(tint: Color? = nil) -> some View {
        modifier(OwnedToastHost(tint: tint))
    }

    /// Like `toastHost(tint:)`, but with a `ToastCenter` you made, so model objects can show
    /// toasts too. Use a separate center for each scene.
    public func toastHost(_ center: ToastCenter, tint: Color? = nil) -> some View {
        modifier(ToastHost(center: center, tint: tint))
    }

    /// Shows `toast` while it's non-nil, driven by your own state. Changing its `id` shows the
    /// new one; setting it to nil dismisses it. Clear your state in the toast's `onDismiss`.
    /// Needs a `toastHost()` further up.
    public func toast(_ toast: Toast?) -> some View {
        modifier(ToastPresenter(toast: toast))
    }
}

private struct OwnedToastHost: ViewModifier {
    let tint: Color?
    @State private var center = ToastCenter()

    func body(content: Content) -> some View {
        content.modifier(ToastHost(center: center, tint: tint))
    }
}

private struct ToastHost: ViewModifier {
    let center: ToastCenter
    let tint: Color?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content
            .environment(center)
            .background {
                ToastWindowInstaller(
                    center: center,
                    environment: ToastEnvironment(
                        colorScheme: colorScheme,
                        locale: locale,
                        layoutDirection: layoutDirection,
                        dynamicTypeSize: dynamicTypeSize,
                        tint: tint
                    )
                )
                .frame(width: 0, height: 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

private struct ToastPresenter: ViewModifier {
    let toast: Toast?

    @Environment(ToastCenter.self) private var center: ToastCenter?
    @State private var source = ToastSource()

    func body(content: Content) -> some View {
        content.onChange(of: toast?.id, initial: true) { oldID, newID in
            guard let center else {
                Logger.toastKit.warning("toast(_:) needs a toastHost() further up the view hierarchy.")
                return
            }
            source.id = newID
            if var toast, let newID {
                // Pass `onDismiss` on only while this toast is still the one our state shows, so
                // replacing it with our own next toast doesn't clear the state we just set.
                let onDismiss = toast.onDismiss
                let source = source
                toast.onDismiss = {
                    guard source.id == newID else { return }
                    source.id = nil
                    onDismiss?()
                }
                center.show(toast)
            } else if let oldID {
                center.dismiss(id: oldID)
            }
        }
    }
}

/// Which toast a `toast(_:)` modifier last asked for.
@MainActor
private final class ToastSource {
    var id: AnyHashable?
}

extension Logger {
    static let toastKit = Logger(subsystem: "ToastKit", category: "Toast")
}
