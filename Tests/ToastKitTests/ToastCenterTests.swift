import Testing
@testable import ToastKit

/// The timer never really waits in these tests: `sleep` returns at once, and each test awaits
/// `pendingDismissal` to see what the timer did.
@MainActor
struct ToastCenterTests {
    private func makeCenter(voiceOver: Bool = false) -> ToastCenter {
        ToastCenter(sleep: { _ in }, isVoiceOverRunning: { voiceOver })
    }

    private func toast(_ id: String, duration: Duration? = .seconds(3), onDismiss: (@MainActor () -> Void)? = nil) -> Toast {
        Toast(id: id, icon: .info, message: "Hello", duration: duration, onDismiss: onDismiss)
    }

    @Test func showingMakesItCurrent() {
        let center = makeCenter()
        center.show(toast("a"))
        #expect(center.current?.id == AnyHashable("a"))
    }

    @Test func goesAwayAfterItsDuration() async {
        let center = makeCenter()
        var dismissed = 0
        center.show(toast("a") { dismissed += 1 })
        await center.pendingDismissal?.value
        #expect(center.current == nil)
        #expect(dismissed == 1)
    }

    @Test func noDurationStaysUp() async {
        let center = makeCenter()
        center.show(toast("a", duration: nil))
        #expect(center.pendingDismissal == nil)
        #expect(center.current?.id == AnyHashable("a"))
    }

    @Test func voiceOverKeepsItUpUntilClosed() {
        let center = makeCenter(voiceOver: true)
        center.show(toast("a"))
        #expect(center.pendingDismissal == nil)
        #expect(center.current?.id == AnyHashable("a"))
    }

    /// The old ToastKit's bug: a first toast's timer hid the second one early.
    @Test func anOlderTimerNeverHidesANewerToast() async {
        let center = makeCenter()
        center.show(toast("a"))
        let firstTimer = center.pendingDismissal
        center.show(toast("b", duration: nil))
        await firstTimer?.value
        #expect(center.current?.id == AnyHashable("b"))
    }

    @Test func replacingCallsTheOldToastsOnDismiss() {
        let center = makeCenter()
        var dismissed: [String] = []
        center.show(toast("a") { dismissed.append("a") })
        center.show(toast("b") { dismissed.append("b") })
        #expect(dismissed == ["a"])
        #expect(center.current?.id == AnyHashable("b"))
    }

    @Test func sameIDUpdatesInPlaceWithoutDismissing() async {
        let center = makeCenter()
        var dismissed = 0
        center.show(Toast.progress("Saving…", id: "save"))
        let before = center.presentation
        center.show(Toast(id: "save", icon: .success, message: "Saved", onDismiss: { dismissed += 1 }))
        #expect(dismissed == 0)
        #expect(center.presentation != before)
        #expect(center.current?.canClose == true)

        // The update brought a duration, so it now times out.
        await center.pendingDismissal?.value
        #expect(center.current == nil)
        #expect(dismissed == 1)
    }

    @Test func dismissByIDIgnoresOtherToasts() {
        let center = makeCenter()
        center.show(toast("b"))
        center.dismiss(id: "a")
        #expect(center.current?.id == AnyHashable("b"))
        center.dismiss(id: "b")
        #expect(center.current == nil)
    }

    @Test func dismissingCancelsTheTimerAndCallsOnDismissOnce() async {
        let center = makeCenter()
        var dismissed = 0
        center.show(toast("a") { dismissed += 1 })
        let timer = center.pendingDismissal
        center.dismiss()
        await timer?.value
        #expect(center.current == nil)
        #expect(dismissed == 1)
    }

    @Test func readyMadeKinds() {
        #expect(Toast.success("Done").feedback == .success)
        #expect(Toast.error("Oops").feedback == .error)
        #expect(Toast.info("FYI").feedback == nil)
        #expect(Toast.progress("Working", id: 1).canClose == false)
        #expect(Toast.progress("Working", id: 1).duration == nil)
    }
}
