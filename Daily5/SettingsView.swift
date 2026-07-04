import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var tasks: [DailyTask]
    @State private var isShowingDeleteNotice = false

    var body: some View {
        NavigationStack {
            ZStack {
                Form {
                    Section("Daily5") {
                        LabeledContent("Platform", value: "iPhone 16 Pro, iOS 26")
                        LabeledContent("Version", value: "3")
                    }

                    Section("Data") {
                        Button("Delete All Data", role: .destructive) {
                            deleteAllData()
                        }
                        .disabled(tasks.isEmpty)
                    }
                }

                if isShowingDeleteNotice {
                    Text("Deleted all data")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(.black.opacity(0.78))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func deleteAllData() {
        for task in tasks {
            modelContext.delete(task)
        }

        do {
            try modelContext.save()
            showDeleteNotice()
        } catch {
            assertionFailure("Failed to delete Daily5 data: \(error)")
        }
    }

    private func showDeleteNotice() {
        withAnimation(.snappy(duration: 0.18)) {
            isShowingDeleteNotice = true
        }

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.snappy(duration: 0.18)) {
                isShowingDeleteNotice = false
            }
        }
    }
}
