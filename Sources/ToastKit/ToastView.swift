import SwiftUI

/// How a toast looks: a rounded bar with an icon, a short message, an optional action button
/// and a close button. Public so you can show one in previews or your own layouts; normally
/// `toastHost()` shows it for you.
public struct ToastView: View {
    let icon: ToastIcon
    let message: Text
    let action: ToastAction?
    /// Nil hides the close button (e.g. while something is still in progress).
    let onClose: (() -> Void)?

    @State private var drag: CGFloat = 0

    public init(icon: ToastIcon, message: Text, action: ToastAction? = nil, onClose: (() -> Void)? = nil) {
        self.icon = icon
        self.message = message
        self.action = action
        self.onClose = onClose
    }

    public var body: some View {
        HStack(spacing: 12) {
            icon.view
                .font(.title3)
                .frame(width: 28)
                .accessibilityHidden(true)

            message
                .font(.headline)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let action {
                Button {
                    action.perform()
                } label: {
                    Label {
                        Text(action.title)
                    } icon: {
                        Image(systemName: action.systemImage)
                    }
                    .font(.headline)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(.tint, in: Capsule())
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }

            if let onClose {
                Button(action: onClose) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Close", bundle: .module))
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, onClose == nil ? 16 : 4)
        .padding(.vertical, 6)
        .frame(minHeight: 56)
        .frame(maxWidth: 560)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 2)
        .offset(y: drag)
        .gesture(swipeToClose, including: onClose == nil ? .subviews : .all)
        .accessibilityElement(children: .contain)
    }

    /// Dragging down follows the finger and closes past a short distance; dragging up resists.
    private var swipeToClose: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                let y = value.translation.height
                drag = y > 0 ? y : y / 6
            }
            .onEnded { value in
                if value.translation.height > 40 || value.predictedEndTranslation.height > 120 {
                    onClose?()
                } else {
                    withAnimation(.snappy) { drag = 0 }
                }
            }
    }
}

#Preview {
    VStack(spacing: 12) {
        ToastView(icon: .symbol("trash"), message: Text(verbatim: "Deleted page 3"), action: .undo {}, onClose: {})
        ToastView(icon: .progress, message: Text(verbatim: "Making your animation…"))
        ToastView(icon: .success, message: Text(verbatim: "Saved to Photos"), onClose: {})
        ToastView(icon: .error, message: Text(verbatim: "That didn't save. Try again?"), onClose: {})
    }
    .padding()
}
