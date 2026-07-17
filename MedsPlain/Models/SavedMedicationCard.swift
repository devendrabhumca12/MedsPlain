import Foundation

struct SavedMedicationCard: Codable, Hashable, Identifiable, Sendable {
    var id: UUID
    var name: String
    var analysis: MedicationAnalysis
    var imageLocalIdentifier: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        analysis: MedicationAnalysis,
        imageLocalIdentifier: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.analysis = analysis
        self.imageLocalIdentifier = imageLocalIdentifier
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
