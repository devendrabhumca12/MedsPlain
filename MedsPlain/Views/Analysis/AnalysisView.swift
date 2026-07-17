import SwiftUI

struct AnalysisView: View {
    @Bindable var viewModel: AnalysisViewModel
    @Binding var navigationPath: [AppRoute]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 24) {
            if let thumbnail = viewModel.thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .accessibilityLabel("Medicine label being analyzed")
            }

            statusSection

            if case .failed = viewModel.state {
                Button("Try Again") {
                    viewModel.retry()
                }
                .buttonStyle(MPButtonStyle())
            }

            if viewModel.state != .success {
                Button("Cancel") {
                    viewModel.cancel()
                    navigationPath.removeLast()
                }
                .buttonStyle(MPSecondaryButtonStyle())
            }
        }
        .padding(20)
        .navigationTitle("Analyzing")
        .navigationBarBackButtonHidden(isLoading)
        .onAppear {
            viewModel.startAnalysis()
        }
        .onDisappear {
            if case .success = viewModel.state { return }
            viewModel.cancel()
        }
        .onChange(of: viewModel.state) { _, newState in
            guard newState == .success, let analysis = viewModel.analysis else { return }
            navigationPath.append(.result(
                analysis: analysis,
                imageData: viewModel.imageData,
                savedCard: nil
            ))
        }
    }

    private var isLoading: Bool {
        if case .loading = viewModel.state { return true }
        return false
    }

    @ViewBuilder
    private var statusSection: some View {
        switch viewModel.state {
        case .idle, .loading:
            VStack(spacing: 16) {
                if !reduceMotion {
                    ProgressView()
                        .controlSize(.large)
                }
                Text(phaseText)
                    .font(MPTypography.sectionTitle)
                    .accessibilityAddTraits(.updatesFrequently)
                Text("Simplifying privately on your iPhone")
                    .font(MPTypography.caption)
                    .foregroundStyle(.secondary)
            }
        case .success:
            Label("Instruction card ready", systemImage: "checkmark.circle.fill")
                .font(MPTypography.sectionTitle)
                .foregroundStyle(.green)
        case .failed:
            VStack(spacing: 8) {
                Label("Could not simplify dosage", systemImage: "exclamationmark.triangle.fill")
                    .font(MPTypography.sectionTitle)
                    .foregroundStyle(.orange)
                if let errorState = viewModel.errorState {
                    Text(errorState.message)
                        .font(MPTypography.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
        case .cancelled:
            Text("Analysis cancelled")
                .font(MPTypography.body)
                .foregroundStyle(.secondary)
        }
    }

    private var phaseText: String {
        if case .loading(let phase) = viewModel.state {
            return phase.rawValue
        }
        return "Preparing"
    }
}
