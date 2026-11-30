import Observation
import SwiftUI
import UIKit

/// Shows one toast at a time in a window scene. `toastHost()` makes one for each scene and puts
/// it in the environment, so any view (including sheets) can reach it with
/// `@Environment(ToastCenter.self)`. Make your own and pass it to `toastHost(_:)` to show
/// toasts from a model object.
///
/// A new toast replaces the one on screen (calling the old one's `onDismiss`). Each toast gets
/// its own timer, cancelled when it's replaced or closed, so an older timer can never hide a
/// newer toast.
@MainActor
@Observable
public final class ToastCenter {
    /// The toast on screen, if any.
    public private(set) var current: Toast?

    /// Changes on every `show`, including in-place updates; drives haptics and the timer.
    private(set) var presentation = UUID()

    /// The pending auto-dismiss, if any. Internal so tests can wait for it.
    @ObservationIgnored private(set) var pendingDismissal: Task<Void, Never>?

    @ObservationIgnored private let sleep: @Sendable (Duration) async throws -> Void
    @ObservationIgnored private let isVoiceOverRunning: @MainActor () -> Bool

    public convenience init() {
        self.init(
            sleep: { try await Task.sleep(for: $0) },
            isVoiceOverRunning: { UIAccessibility.isVoiceOverRunning }
        )
    }

    init(
        sleep: @escaping @Sendable (Duration) async throws -> Void,
        isVoiceOverRunning: @escaping @MainActor () -> Bool
    ) {
        self.sleep = sleep
        self.isVoiceOverRunning = isVoiceOverRunning
    }

    /// Shows a toast, replacing the current one, or updating it in place if the ids match.
    public func show(_ toast: Toast) {
        let replaced = current.flatMap { $0.id == toast.id ? nil : $0 }
        current = toast
        presentation = UUID()
        replaced?.onDismiss?()
        scheduleDismissal(of: toast)

        if isVoiceOverRunning() {
            UIAccessibility.post(notification: .announcement, argument: String(localized: toast.message))
        }
    }

    /// A quick way to show a plain message.
    public func show(
        _ message: LocalizedStringResource,
        icon: ToastIcon = .info,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(4)
    ) {
        show(Toast(icon: icon, message: message, action: action, duration: duration))
    }

    /// Dismisses whatever is showing.
    public func dismiss() {
        guard let toast = current else { return }
        pendingDismissal?.cancel()
        pendingDismissal = nil
        current = nil
        toast.onDismiss?()
    }

    /// Dismisses the toast with this id, if it's still the one showing.
    public func dismiss(id: AnyHashable) {
        guard current?.id == id else { return }
        dismiss()
    }

    private func scheduleDismissal(of toast: Toast) {
        pendingDismissal?.cancel()
        pendingDismissal = nil
        guard let duration = toast.duration, !isVoiceOverRunning() else { return }

        let presentation = presentation
        let sleep = sleep
        pendingDismissal = Task { [weak self] in
            try? await sleep(duration)
            guard !Task.isCancelled, let self, self.presentation == presentation else { return }
            self.dismiss()
        }
    }
}
