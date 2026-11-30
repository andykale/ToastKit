import SwiftUI

/// One message to show: an icon, a short line of text, and optionally a button (like Undo).
///
/// Showing a toast with the same `id` as the one on screen updates it in place (for example a
/// "Saving…" spinner turning into "Saved"), restarting its timer. A different `id` replaces it.
public struct Toast {
    public var id: AnyHashable
    public var icon: ToastIcon
    public var message: LocalizedStringResource
    public var action: ToastAction?
    /// How long it stays up. Nil keeps it until it's closed or replaced. With VoiceOver on,
    /// every toast stays until closed, so there's time to reach its buttons.
    public var duration: Duration?
    /// Whether the person can close it (hide this while something is still in progress).
    public var canClose: Bool
    /// A haptic played as it appears.
    public var feedback: SensoryFeedback?
    /// Called once when it goes away for any reason: timed out, closed, swiped away, replaced
    /// by a different toast, or dismissed in code.
    public var onDismiss: (@MainActor () -> Void)?

    public init(
        id: AnyHashable = UUID(),
        icon: ToastIcon,
        message: LocalizedStringResource,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(4),
        canClose: Bool = true,
        feedback: SensoryFeedback? = nil,
        onDismiss: (@MainActor () -> Void)? = nil
    ) {
        self.id = id
        self.icon = icon
        self.message = message
        self.action = action
        self.duration = duration
        self.canClose = canClose
        self.feedback = feedback
        self.onDismiss = onDismiss
    }
}

// MARK: - Ready-made kinds

extension Toast {
    /// A green tick, with a success haptic.
    public static func success(
        _ message: LocalizedStringResource,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(3)
    ) -> Toast {
        Toast(icon: .success, message: message, action: action, duration: duration, feedback: .success)
    }

    /// An orange warning sign, with a warning haptic.
    public static func warning(
        _ message: LocalizedStringResource,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(5)
    ) -> Toast {
        Toast(icon: .warning, message: message, action: action, duration: duration, feedback: .warning)
    }

    /// A red error sign, with an error haptic.
    public static func error(
        _ message: LocalizedStringResource,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(5)
    ) -> Toast {
        Toast(icon: .error, message: message, action: action, duration: duration, feedback: .error)
    }

    /// An information sign, no haptic.
    public static func info(
        _ message: LocalizedStringResource,
        action: ToastAction? = nil,
        duration: Duration? = .seconds(4)
    ) -> Toast {
        Toast(icon: .info, message: message, action: action, duration: duration)
    }

    /// A spinner that stays up and can't be closed, for work still in progress. Show a toast
    /// with the same `id` when it's done to turn it into the result.
    public static func progress(_ message: LocalizedStringResource, id: AnyHashable) -> Toast {
        Toast(id: id, icon: .progress, message: message, duration: nil, canClose: false)
    }
}
