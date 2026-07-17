import SwiftUI

struct ResultView: View {
    @Bindable var viewModel: ResultViewModel
    @Binding var navigationPath: [AppRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                InstructionCardView(analysis: viewModel.analysis)
                actionButtons
            }
            .padding(20)
        }
        .navigationTitle(viewModel.savedCard?.name ?? "Instruction Card")
        .toolbar {
            if viewModel.isSaved {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        Task { await viewModel.deleteSavedCard() }
                    } label: {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("Delete saved card")
                }
            }
        }
        .sheet(isPresented: $viewModel.showSaveSheet) {
            saveSheet
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            ShareSheet(items: [viewModel.shareText])
        }
        .alert("Save Failed", isPresented: Binding(
            get: { viewModel.saveError != nil },
            set: { if !$0 { viewModel.saveError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.saveError ?? "")
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.showShareSheet = true
            } label: {
                Label("Share Card", systemImage: "square.and.arrow.up")
            }
            .buttonStyle(MPSecondaryButtonStyle())

            if !viewModel.isSaved {
                Button {
                    viewModel.prepareSave()
                } label: {
                    Label("Save Card", systemImage: "square.and.arrow.down")
                }
                .buttonStyle(MPButtonStyle())
            } else {
                Label("Saved", systemImage: "checkmark.circle.fill")
                    .font(MPTypography.sectionTitle)
                    .foregroundStyle(.green)
                    .frame(maxWidth: .infinity)
            }

            Button {
                navigationPath = []
            } label: {
                Label("Scan Another Label", systemImage: "camera")
            }
            .buttonStyle(MPSecondaryButtonStyle())
        }
    }

    private var saveSheet: some View {
        NavigationStack {
            Form {
                Section("Card Name") {
                    TextField("Ibuprofen 200 mg", text: $viewModel.itemName)
                }
            }
            .navigationTitle("Save Card")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.showSaveSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await viewModel.save() }
                    }
                    .disabled(viewModel.isSaving || viewModel.itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
