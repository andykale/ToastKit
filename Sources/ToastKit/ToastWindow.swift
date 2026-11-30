import SwiftUI
import UIKit

/// A see-through window floating above everything else in its scene, including sheets,
/// full-screen covers, popovers and alerts, which a plain overlay can't do (UIKit presents
/// those above your whole view hierarchy).
///
/// Only the toast itself takes touches: anywhere else, touches fall through to the app's own
/// window. The toast reports its frame (`touchableRect`) rather than relying on how SwiftUI
/// hit-tests its views, which changed in iOS 18.
final class ToastWindow: UIWindow {
    var touchableRect: CGRect?

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let touchableRect, touchableRect.contains(point) else { return nil }
        return super.hitTest(point, with: event)
    }

    /// Never take the keyboard or key focus from the app's window.
    override var canBecomeKey: Bool { false }
}

/// Hosts the toast overlay, but leaves the status bar and rotation to the app's own window
/// (otherwise the topmost window's controller would decide them).
final class ToastHostingController<Content: View>: UIHostingController<Content> {
    weak var appWindow: UIWindow?

    private var appController: UIViewController? {
        var controller = appWindow?.rootViewController
        while let presented = controller?.presentedViewController, !presented.isBeingDismissed {
            controller = presented
        }
        return controller
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        appController?.preferredStatusBarStyle ?? super.preferredStatusBarStyle
    }

    override var prefersStatusBarHidden: Bool {
        appController?.prefersStatusBarHidden ?? super.prefersStatusBarHidden
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        appWindow?.rootViewController?.supportedInterfaceOrientations ?? super.supportedInterfaceOrientations
    }
}
