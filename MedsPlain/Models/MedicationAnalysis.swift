import Foundation

struct MedicationAnalysis: Codable, Hashable, Identifiable, Sendable {
    var id: UUID
    var medicineName: String?
    var plainSummary: String
    var doseAmount: String
    var frequency: String
    var route: String?
    var timingNotes: [String]
    var warnings: [String]
    var questionsForPharmacist: [String]
    var sourceText: String
    var confidence: AnalysisConfidence
    var retakeSuggestion: String?
    var createdAt: Date

    var requiresPharmacistCheck: Bool {
        confidence.isLow || doseAmount.isEmpty || frequency.isEmpty
    }

    var hasActionableDosage: Bool {
        !doseAmount.isEmpty && !frequency.isEmpty && !confidence.isLow
    }

    init(
        id: UUID = UUID(),
        medicineName: String? = nil,
        plainSummary: String,
        doseAmount: String,
        frequency: String,
        route: String? = nil,
        timingNotes: [String] = [],
        warnings: [String] = [],
        questionsForPharmacist: [String] = [],
        sourceText: String,
        confidence: AnalysisConfidence,
        retakeSuggestion: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.medicineName = medicineName
        self.plainSummary = plainSummary
        self.doseAmount = doseAmount
        self.frequency = frequency
        self.route = route
        self.timingNotes = timingNotes
        self.warnings = warnings
        self.questionsForPharmacist = questionsForPharmacist
        self.sourceText = sourceText
        self.confidence = confidence
        self.retakeSuggestion = retakeSuggestion
        self.createdAt = createdAt
    }
}
