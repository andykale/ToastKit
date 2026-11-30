import SwiftUI
import UIKit

/// An invisible view in the app's hierarchy. When it lands in a window, it puts a
/// `ToastWindow` on that window's scene; when it goes away, so does the toast window.
/// So each scene (each window on iPad) gets its own toasts.
struct ToastWindowInstaller: UIViewRepresentable {
    let center: ToastCenter
    let environment: ToastEnvironment

    func makeCoordinator() -> ToastWindowOwner {
        ToastWindowOwner(center: center, environment: environment)
    }

    func makeUIView(context: Context) -> SceneProbe {
        let probe = SceneProbe()
        let owner = context.coordinator
        probe.onWindowChange = { [weak owner] window in
            owner?.attach(to: window)
        }
        return probe
    }

    func updateUIView(_ probe: SceneProbe, context: Context) {
        context.coordinator.update(center: center, environment: environment)
    }

    static func dismantleUIView(_ probe: SceneProbe, coordinator: ToastWindowOwner) {
        probe.onWindowChange = nil
        coordinator.detach()
    }
}

/// Reports which window it's in.
final class SceneProbe: UIView {
    var onWindowChange: ((UIWindow?) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        onWindowChange?(window)
    }
}

/// Owns one scene's toast window.
@MainActor
final class ToastWindowOwner {
    private var center: ToastCenter
    private var environment: ToastEnvironment
    private var window: ToastWindow?
    private var host: ToastHostingController<ToastOverlay>?

    init(center: ToastCenter, environment: ToastEnvironment) {
        self.center = center
        self.environment = environment
    }

    func attach(to appWindow: UIWindow?) {
        guard let appWindow, let scene = appWindow.windowScene else {
            detach()
            return
        }
        if let window, window.windowScene === scene {
            host?.appWindow = appWindow
            return
        }
        detach()

        let window = ToastWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear

        let host = ToastHostingController(rootView: overlay())
        host.view.backgroundColor = .clear
        host.appWindow = appWindow
        window.rootViewController = host
        window.isHidden = false

        self.window = window
        self.host = host
    }

    func update(center: ToastCenter, environment: ToastEnvironment) {
        guard center !== self.center || environment != self.environment else { return }
        self.center = center
        self.environment = environment
        host?.rootView = overlay()
    }

    func detach() {
        window?.isHidden = true
        window?.rootViewController = nil
        window = nil
        host = nil
    }

    private func overlay() -> ToastOverlay {
        ToastOverlay(center: center, environment: environment) { [weak self] frame in
            self?.window?.touchableRect = frame
        }
    }
}
