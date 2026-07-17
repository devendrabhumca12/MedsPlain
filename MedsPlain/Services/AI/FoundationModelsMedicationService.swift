import Foundation

#if canImport(FoundationModels)
import FoundationModels

@available(iOS 26.0, *)
@Generable
struct GeneratedMedicationAnalysis {
    @Guide(description: "Medicine name as seen on the label, or empty if unknown")
    var medicineNameText: String

    @Guide(description: "One short plain sentence summarizing how to take the medicine")
    var plainSummary: String

    @Guide(description: "Dose amount exactly as supported by the label text, or empty if unclear")
    var doseAmount: String

    @Guide(description: "How often to take the medicine, based only on label text, or empty if unclear")
    var frequency: String

    @Guide(description: "Route such as oral or topical only if visible on the label, otherwise empty")
    var route: String

    @Guide(description: "Timing notes such as with food, bedtime, or intervals supported by the label")
    var timingNotes: [String]

    @Guide(description: "Warnings supported by the label text")
    var warnings: [String]

    @Guide(description: "Questions for a pharmacist when the label is ambiguous or incomplete")
    var questionsForPharmacist: [String]

    @Guide(description: "Confidence level: high, medium, or low")
    var confidenceLevel: String

    @Guide(description: "Confidence score from 0.0 to 1.0")
    var confidenceScore: Double

    @Guide(description: "Why confidence was assigned")
    var confidenceReason: String

    @Guide(description: "Suggestion for retaking the photo if needed, or empty")
    var retakeSuggestion: String
}

@available(iOS 26.0, *)
final class FoundationModelsMedicationService: MedicationAIService, @unchecked Sendable {
    private let availabilityService: ModelAvailabilityService
    private let promptBuilder: PromptBuilder
    private var warmedSession: LanguageModelSession?

    init(
        availabilityService: ModelAvailabilityService = ModelAvailabilityService(),
        promptBuilder: PromptBuilder = PromptBuilder()
    ) {
        self.availabilityService = availabilityService
        self.promptBuilder = promptBuilder
    }

    func prewarm() async {
        guard case .available = availabilityService.currentState() else { return }
        warmedSession = LanguageModelSession(instructions: PromptBuilder.sessionInstructions)
    }

    func analyzeDosage(ocrText: String, localeIdentifier: String) async throws -> MedicationAnalysis {
        let trimmed = ocrText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AnalysisError.emptyOCR }

        switch availabilityService.currentState() {
        case .available:
            break
        case .modelNotReady:
            throw AnalysisError.modelNotReady
        case .unavailable(let reason):
            throw AnalysisError.modelUnavailable(reason)
        }

        let session = warmedSession ?? LanguageModelSession(instructions: PromptBuilder.sessionInstructions)
        warmedSession = session

        do {
            let response = try await session.respond(
                to: promptBuilder.buildPrompt(ocrText: trimmed, localeIdentifier: localeIdentifier),
                generating: GeneratedMedicationAnalysis.self
            )
            return mapGenerated(response.content, sourceText: trimmed)
        } catch let error as LanguageModelSession.GenerationError {
            if case .exceededContextWindowSize = error {
                throw AnalysisError.contextTooLarge
            }
            throw AnalysisError.generationFailed
        } catch is CancellationError {
            throw AnalysisError.cancelled
        } catch {
            throw AnalysisError.generationFailed
        }
    }

    private func mapGenerated(_ generated: GeneratedMedicationAnalysis, sourceText: String) -> MedicationAnalysis {
        let medicineName = generated.medicineNameText.trimmingCharacters(in: .whitespacesAndNewlines)
        let doseAmount = generated.doseAmount.trimmingCharacters(in: .whitespacesAndNewlines)
        let frequency = generated.frequency.trimmingCharacters(in: .whitespacesAndNewlines)
        let route = generated.route.trimmingCharacters(in: .whitespacesAndNewlines)
        let retake = generated.retakeSuggestion.trimmingCharacters(in: .whitespacesAndNewlines)

        let confidence = AnalysisConfidence(
            level: ConfidenceLevel(from: generated.confidenceLevel),
            score: min(max(generated.confidenceScore, 0), 1),
            reason: generated.confidenceReason.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        return MedicationAnalysis(
            medicineName: medicineName.isEmpty ? nil : medicineName,
            plainSummary: generated.plainSummary.trimmingCharacters(in: .whitespacesAndNewlines),
            doseAmount: doseAmount,
            frequency: frequency,
            route: route.isEmpty ? nil : route,
            timingNotes: generated.timingNotes
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            warnings: generated.warnings
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            questionsForPharmacist: generated.questionsForPharmacist
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            sourceText: sourceText,
            confidence: confidence,
            retakeSuggestion: retake.isEmpty ? nil : retake
        )
    }
}

@available(iOS 26.0, *)
final class ModelAvailabilityService: ModelAvailabilityServiceProtocol, @unchecked Sendable {
    func currentState() -> ModelAvailabilityState {
        guard #available(iOS 26.0, *) else {
            return .unavailable(reason: "MedsPlain requires iOS 26 or later.")
        }

        #if canImport(FoundationModels)
        switch SystemLanguageModel.default.availability {
        case .available:
            return .available
        case .unavailable(let reason):
            return mapUnavailable(reason)
        }
        #else
        return .unavailable(reason: "Foundation Models are not available in this build.")
        #endif
    }

    func userFacingMessage(for state: ModelAvailabilityState) -> String {
        switch state {
        case .available:
            "Apple Intelligence is available on this device."
        case .modelNotReady:
            "Apple Intelligence is preparing. Try again shortly."
        case .unavailable(let reason):
            reason
        }
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func mapUnavailable(_ reason: SystemLanguageModel.Availability.UnavailableReason) -> ModelAvailabilityState {
        switch reason {
        case .deviceNotEligible:
            .unavailable(reason: "This device does not support Apple Intelligence.")
        case .appleIntelligenceNotEnabled:
            .unavailable(reason: "Enable Apple Intelligence in Settings to simplify medicine labels.")
        case .modelNotReady:
            .modelNotReady
        @unknown default:
            .unavailable(reason: "On-device AI is temporarily unavailable.")
        }
    }
    #endif
}

#else

final class FoundationModelsMedicationService: MedicationAIService, @unchecked Sendable {
    private let availabilityService: ModelAvailabilityService

    init(availabilityService: ModelAvailabilityService = ModelAvailabilityService()) {
        self.availabilityService = availabilityService
    }

    func prewarm() async {}

    func analyzeDosage(ocrText: String, localeIdentifier: String) async throws -> MedicationAnalysis {
        _ = localeIdentifier
        let trimmed = ocrText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AnalysisError.emptyOCR }

        switch availabilityService.currentState() {
        case .available:
            break
        case .modelNotReady:
            throw AnalysisError.modelNotReady
        case .unavailable(let reason):
            throw AnalysisError.modelUnavailable(reason)
        }

        throw AnalysisError.modelUnavailable("Foundation Models are not available in this build.")
    }
}

final class ModelAvailabilityService: ModelAvailabilityServiceProtocol, @unchecked Sendable {
    func currentState() -> ModelAvailabilityState {
        .unavailable(reason: "Foundation Models are not available in this build.")
    }

    func userFacingMessage(for state: ModelAvailabilityState) -> String {
        switch state {
        case .available:
            "Apple Intelligence is available on this device."
        case .modelNotReady:
            "Apple Intelligence is preparing. Try again shortly."
        case .unavailable(let reason):
            reason
        }
    }
}

#endif

private extension ConfidenceLevel {
    init(from rawValue: String) {
        switch rawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "high": self = .high
        case "medium": self = .medium
        default: self = .low
        }
    }
}
