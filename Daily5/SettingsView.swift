import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: TaskStore
    @Environment(\.dismiss) private var dismiss
    @State private var importResult: LegacyImportResult?
    @State private var showingAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Legacy Import") {
                    Text("By default, this app starts fresh. If you have a legacy Daily5 database in Documents, you can import it here.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    Button("Import Legacy Data") {
                        importResult = store.importLegacyData()
                        showingAlert = true
                    }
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
            .alert("Legacy Import", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(importResult?.summary ?? "No results available.")
            }
        }
    }
}
