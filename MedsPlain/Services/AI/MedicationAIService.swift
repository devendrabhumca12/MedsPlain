import Foundation

enum AnalysisError: LocalizedError, Equatable {
    case modelUnavailable(String)
    case modelNotReady
    case emptyOCR
    case imageProcessingFailed
    case generationFailed
    case cancelled
    case contextTooLarge
    case insufficientDosageInfo

    var errorDescription: String? {
        switch self {
        case .modelUnavailable(let reason):
            reason
        case .modelNotReady:
            "Apple Intelligence is still preparing on this device. Try again in a moment."
        case .emptyOCR:
            "No readable text was found. Move closer, improve lighting, and try again."
        case .imageProcessingFailed:
            "The photo could not be processed. Please retake the image."
        case .generationFailed:
            "Dosage instructions could not be generated. Please try again."
        case .cancelled:
            "Analysis was cancelled."
        case .contextTooLarge:
            "The label image is too complex. Try a tighter crop of the dosage section."
        case .insufficientDosageInfo:
            "The dosage section is unclear. Check with your pharmacist before using this medicine."
        }
    }
}

protocol MedicationAIService: Sendable {
    func analyzeDosage(ocrText: String, localeIdentifier: String) async throws -> MedicationAnalysis
    func prewarm() async
}
