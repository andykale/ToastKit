import SwiftUI

/// A button in a toast, like Undo. Tapping it also dismisses the toast.
public struct ToastAction {
    public var title: LocalizedStringResource
    public var systemImage: String
    public var perform: @MainActor () -> Void

    public init(_ title: LocalizedStringResource, systemImage: String, perform: @escaping @MainActor () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.perform = perform
    }

    public static func undo(_ perform: @escaping @MainActor () -> Void) -> ToastAction {
        ToastAction(LocalizedStringResource("Undo", bundle: .atURL(Bundle.module.bundleURL)),
                    systemImage: "arrow.uturn.backward", perform: perform)
    }
}
