import SwiftUI

/// The SwiftUI content of a `ToastWindow`: the current toast along the bottom, or nothing.
struct ToastOverlay: View {
    let center: ToastCenter
    /// Values from the app's own view hierarchy, which doesn't reach this window by itself.
    let environment: ToastEnvironment
    /// The toast's frame in window coordinates, so only it takes touches.
    let onToastFrameChange: (CGRect?) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.clear

            if let toast = center.current {
                ToastView(
                    icon: toast.icon,
                    message: Text(toast.message),
                    action: toast.action.map { action in
                        ToastAction(action.title, systemImage: action.systemImage) {
                            action.perform()
                            center.dismiss(id: toast.id)
                        }
                    },
                    onClose: toast.canClose ? { center.dismiss(id: toast.id) } : nil
                )
                .id(toast.id)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                    onToastFrameChange(frame)
                }
                .padding()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.snappy, value: center.current?.id)
        .sensoryFeedback(trigger: center.presentation) { _, _ in
            center.current?.feedback
        }
        .onChange(of: center.current == nil) { _, isEmpty in
            if isEmpty { onToastFrameChange(nil) }
        }
        .carryingEnvironment(environment)
    }
}

/// The parts of the app's environment that should carry over into the toast window.
struct ToastEnvironment: Equatable {
    var colorScheme: ColorScheme
    var locale: Locale
    var layoutDirection: LayoutDirection
    var dynamicTypeSize: DynamicTypeSize
    var tint: Color?
}

private extension View {
    func carryingEnvironment(_ values: ToastEnvironment) -> some View {
        self
            .environment(\.colorScheme, values.colorScheme)
            .environment(\.locale, values.locale)
            .environment(\.layoutDirection, values.layoutDirection)
            .dynamicTypeSize(values.dynamicTypeSize)
            .tint(values.tint)
    }
}
