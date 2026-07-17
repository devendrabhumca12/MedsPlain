import Foundation

struct ErrorState: Equatable, Sendable {
    let title: String
    let message: String
    let recoverySuggestion: String?

    init(title: String, message: String, recoverySuggestion: String? = nil) {
        self.title = title
        self.message = message
        self.recoverySuggestion = recoverySuggestion
    }

    static func from(_ error: Error) -> ErrorState {
        if let analysisError = error as? AnalysisError {
            return ErrorState(
                title: "Analysis Failed",
                message: analysisError.localizedDescription,
                recoverySuggestion: recoverySuggestion(for: analysisError)
            )
        }

        if let storageError = error as? StorageError {
            return ErrorState(
                title: "Storage Error",
                message: storageError.localizedDescription,
                recoverySuggestion: "Restart the app and try again."
            )
        }

        return ErrorState(
            title: "Something Went Wrong",
            message: error.localizedDescription,
            recoverySuggestion: nil
        )
    }

    private static func recoverySuggestion(for error: AnalysisError) -> String? {
        switch error {
        case .emptyOCR, .imageProcessingFailed, .contextTooLarge:
            "Retake the photo with better lighting and focus on the dosage section."
        case .insufficientDosageInfo:
            "Ask your pharmacist to confirm the correct dosage."
        case .modelUnavailable, .modelNotReady:
            "Enable Apple Intelligence in Settings or try again shortly."
        default:
            "Try again with a clearer photo of the dosage section."
        }
    }
}
