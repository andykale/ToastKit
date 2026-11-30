import SwiftUI

/// The picture at the start of a toast.
public enum ToastIcon: Sendable {
    /// An SF Symbol in a colour.
    case symbol(String, Color = .primary)
    /// A spinner, for something still happening.
    case progress

    public static let success = ToastIcon.symbol("checkmark.circle.fill", .green)
    public static let warning = ToastIcon.symbol("exclamationmark.triangle.fill", .orange)
    public static let error = ToastIcon.symbol("xmark.octagon.fill", .red)
    public static let info = ToastIcon.symbol("info.circle.fill", .blue)

    @ViewBuilder
    var view: some View {
        switch self {
        case .symbol(let name, let color):
            Image(systemName: name)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(color)
        case .progress:
            ProgressView()
        }
    }
}
