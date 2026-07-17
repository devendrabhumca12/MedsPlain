import Foundation
import UIKit

enum OCRReviewState: Equatable, Sendable {
    case idle
    case loading
    case ready
    case failed(String)
}

@MainActor
@Observable
final class OCRReviewViewModel {
    private let environment: AppEnvironment

    let imageData: Data
    var extractedText = ""
    var state: OCRReviewState = .idle
    var errorState: ErrorState?
    var thumbnail: UIImage?

    private var ocrTask: Task<Void, Never>?

    init(environment: AppEnvironment, imageData: Data) {
        self.environment = environment
        self.imageData = imageData
        self.thumbnail = UIImage(data: imageData)
    }

    func startOCR() {
        guard ocrTask == nil else { return }

        ocrTask = Task {
            await runOCR()
        }
    }

    func retry() {
        extractedText = ""
        errorState = nil
        ocrTask = nil
        startOCR()
    }

    func cancel() {
        ocrTask?.cancel()
        ocrTask = nil
        state = .failed("OCR cancelled")
    }

    var canContinue: Bool {
        !extractedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func runOCR() async {
        state = .loading
        errorState = nil

        do {
            try Task.checkCancellation()
            let text = try await environment.ocrService.extractText(from: imageData)
            try Task.checkCancellation()
            extractedText = text
            state = .ready
            Haptics.success()
        } catch is CancellationError {
            state = .failed("OCR cancelled")
        } catch {
            errorState = ErrorState.from(error)
            state = .failed(error.localizedDescription)
            Haptics.warning()
            MPLogger.analysis.error("OCR failed: \(error.localizedDescription)")
        }

        ocrTask = nil
    }
}
