import SwiftUI

struct OCRReviewView: View {
    @Bindable var viewModel: OCRReviewViewModel
    @Binding var navigationPath: [AppRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let thumbnail = viewModel.thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .accessibilityLabel("Captured medicine label")
                }

                Text("Review extracted text")
                    .font(MPTypography.sectionTitle)
                    .accessibilityAddTraits(.isHeader)

                Text("Correct any OCR mistakes before simplifying the dosage. MedsPlain only rephrases what you confirm here.")
                    .font(MPTypography.caption)
                    .foregroundStyle(.secondary)

                statusSection

                if viewModel.state == .ready {
                    TextEditor(text: $viewModel.extractedText)
                        .frame(minHeight: 180)
                        .padding(8)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityLabel("Extracted label text")
                        .accessibilityHint("Edit the text read from the medicine label")

                    Button {
                        navigationPath.append(.analysis(
                            imageData: viewModel.imageData,
                            reviewedText: viewModel.extractedText
                        ))
                        Haptics.light()
                    } label: {
                        Label("Simplify Dosage", systemImage: "text.badge.checkmark")
                    }
                    .buttonStyle(MPButtonStyle())
                    .disabled(!viewModel.canContinue)
                }

                if case .failed = viewModel.state {
                    Button("Try Again") {
                        viewModel.retry()
                    }
                    .buttonStyle(MPButtonStyle())
                }
            }
            .padding(20)
        }
        .navigationTitle("Review Text")
        .onAppear {
            viewModel.startOCR()
        }
        .onDisappear {
            if viewModel.state != .ready {
                viewModel.cancel()
            }
        }
    }

    @ViewBuilder
    private var statusSection: some View {
        switch viewModel.state {
        case .idle, .loading:
            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                Text("Reading label on your iPhone")
                    .font(MPTypography.body)
                    .foregroundStyle(.secondary)
                    .accessibilityAddTraits(.updatesFrequently)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        case .ready:
            Label("Text ready for review", systemImage: "checkmark.circle.fill")
                .font(MPTypography.body)
                .foregroundStyle(.green)
        case .failed:
            VStack(spacing: 8) {
                Label("Could not read label", systemImage: "exclamationmark.triangle.fill")
                    .font(MPTypography.sectionTitle)
                    .foregroundStyle(.orange)
                if let errorState = viewModel.errorState {
                    Text(errorState.message)
                        .font(MPTypography.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}
