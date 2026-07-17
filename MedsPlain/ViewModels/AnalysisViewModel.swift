import Foundation
import UIKit

@MainActor
@Observable
final class AnalysisViewModel {
    private let environment: AppEnvironment

    let imageData: Data
    let reviewedText: String
    var state: AnalysisState = .idle
    var analysis: MedicationAnalysis?
    var errorState: ErrorState?
    var thumbnail: UIImage?

    private var analysisTask: Task<Void, Never>?

    init(environment: AppEnvironment, imageData: Data, reviewedText: String) {
        self.environment = environment
        self.imageData = imageData
        self.reviewedText = reviewedText
        self.thumbnail = UIImage(data: imageData)
    }

    func startAnalysis() {
        guard analysisTask == nil else { return }

        analysisTask = Task {
            await runAnalysis()
        }
    }

    func cancel() {
        analysisTask?.cancel()
        analysisTask = nil
        state = .cancelled
    }

    func retry() {
        analysis = nil
        errorState = nil
        analysisTask = nil
        startAnalysis()
    }

    private func runAnalysis() async {
        state = .loading(.reviewingText)
        errorState = nil

        do {
            try Task.checkCancellation()

            let trimmed = reviewedText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { throw AnalysisError.emptyOCR }

            state = .loading(.simplifyingDosage)
            try Task.checkCancellation()

            let locale = Locale.current.identifier
            state = .loading(.buildingCard)

            let result = try await environment.aiService.analyzeDosage(
                ocrText: trimmed,
                localeIdentifier: locale
            )

            try Task.checkCancellation()

            analysis = result
            state = .success
            Haptics.success()
        } catch is CancellationError {
            state = .cancelled
        } catch {
            errorState = ErrorState.from(error)
            state = .failed(error.localizedDescription)
            Haptics.warning()
            MPLogger.analysis.error("Analysis failed: \(error.localizedDescription)")
        }

        analysisTask = nil
    }
}
