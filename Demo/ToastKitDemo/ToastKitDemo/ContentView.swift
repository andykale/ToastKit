import SwiftUI
import ToastKit

/// Tries every kind of toast, and shows them over a sheet, a full-screen cover and an alert.
struct ContentView: View {
    @Environment(ToastCenter.self) private var toasts
    @State private var showingSheet = ProcessInfo.processInfo.arguments.contains("-demoSheet")
    @State private var showingCover = false
    @State private var showingAlert = false
    @State private var items = ["Apple", "Banana", "Cherry", "Damson"]

    var body: some View {
        NavigationStack {
            List {
                Section("Kinds") {
                    Button("Success") { toasts.show(.success("Saved to Photos")) }
                    Button("Warning") { toasts.show(.warning("Battery is low")) }
                    Button("Error") { toasts.show(.error("That didn't save. Try again?")) }
                    Button("Info") { toasts.show("You're viewing a demo.") }
                    Button("Progress, then done") { saveSlowly() }
                }

                Section("Undo") {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                    }
                    .onDelete(perform: delete)
                }

                Section("Above everything") {
                    Button("Open a sheet") { showingSheet = true }
                    Button("Open a full-screen cover") { showingCover = true }
                    Button("Show an alert, then a toast") {
                        showingAlert = true
                        toasts.show(.info("Still on top of the alert"))
                    }
                }
            }
            .navigationTitle("ToastKit")
        }
        .sheet(isPresented: $showingSheet) {
            PresentedDemo(title: "A sheet")
                .presentationDetents([.medium, .large])
        }
        .fullScreenCover(isPresented: $showingCover) {
            PresentedDemo(title: "A full-screen cover")
        }
        .alert("An alert", isPresented: $showingAlert) {
            Button("OK") {}
        }
    }

    private func delete(at offsets: IndexSet) {
        let before = items
        items.remove(atOffsets: offsets)
        toasts.show(Toast(
            icon: .symbol("trash"),
            message: "Deleted \(offsets.count) item",
            action: .undo { items = before }
        ))
    }

    private func saveSlowly() {
        toasts.show(.progress("Saving…", id: "save"))
        Task {
            try? await Task.sleep(for: .seconds(2))
            toasts.show(Toast(id: "save", icon: .success, message: "Saved", feedback: .success))
        }
    }
}

/// The inside of a sheet or cover, showing toasts both ways: through the center, and driven
/// by its own state with `.toast(_:)`.
private struct PresentedDemo: View {
    let title: String
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.dismiss) private var dismiss
    @State private var copies = 0
    /// Which copy the toast is about; nil when no toast is showing.
    @State private var copiedCount: Int?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Button("Show a toast") { toasts.show(.success("Shown above \(title.lowercased())")) }
                Button("Copy (state-driven toast)") {
                    copies += 1
                    copiedCount = copies
                }
            }
            .buttonStyle(.borderedProminent)
            .navigationTitle(title)
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
        .toast(copiedCount.map { count in
            Toast(
                id: count,
                icon: .symbol("doc.on.doc"),
                message: "Made copy \(count)",
                onDismiss: { copiedCount = nil }
            )
        })
        .task {
            if ProcessInfo.processInfo.arguments.contains("-demoSheet") {
                toasts.show(Toast(icon: .symbol("trash"), message: "Deleted page 3", action: .undo {}, duration: nil))
            }
        }
    }
}

#Preview {
    ContentView()
        .toastHost()
}
