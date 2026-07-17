import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel
    var onShowTutorial: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss

    @State private var showClearConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Help") {
                    Button {
                        dismiss()
                        onShowTutorial?()
                    } label: {
                        Label("How It Works", systemImage: "book.pages")
                    }
                }

                Section("Apple Intelligence") {
                    Label(viewModel.modelAvailabilityMessage, systemImage: "sparkles")
                        .font(MPTypography.body)
                }

                Section("Privacy") {
                    Text("Your medicine photos and label text are analyzed on this iPhone and are never uploaded.")
                        .font(MPTypography.caption)
                        .foregroundStyle(.secondary)

                    Toggle("Keep photo thumbnails", isOn: Binding(
                        get: { viewModel.settings.keepOriginalPhotos },
                        set: { viewModel.toggleKeepPhotos($0) }
                    ))
                }

                Section("Safety") {
                    Text("MedsPlain is a label readability tool. It does not diagnose, recommend treatment, or change dosage. Always confirm with your pharmacist or clinician.")
                        .font(MPTypography.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Data") {
                    Button(role: .destructive) {
                        showClearConfirmation = true
                    } label: {
                        if viewModel.isClearing {
                            ProgressView()
                        } else {
                            Text("Clear All Saved Cards")
                        }
                    }
                    .disabled(viewModel.isClearing)
                }

                Section("About") {
                    LabeledContent("Version", value: "1.0")
                    LabeledContent("Processing", value: "On-device only")
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                viewModel.refreshAvailability()
                viewModel.markPrivacyIntroSeen()
            }
            .confirmationDialog(
                "Clear all saved medicine cards and images?",
                isPresented: $showClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear All Data", role: .destructive) {
                    Task { await viewModel.clearAllData() }
                }
                Button("Cancel", role: .cancel) {}
            }
            .alert("Clear Failed", isPresented: Binding(
                get: { viewModel.clearError != nil },
                set: { if !$0 { viewModel.clearError = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.clearError ?? "")
            }
        }
    }
}
