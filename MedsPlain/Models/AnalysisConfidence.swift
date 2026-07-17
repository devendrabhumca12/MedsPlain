import Foundation

enum ConfidenceLevel: String, Codable, CaseIterable, Sendable {
    case high
    case medium
    case low

    var displayName: String {
        switch self {
        case .high: "High confidence"
        case .medium: "Medium confidence"
        case .low: "Low confidence"
        }
    }

    var systemImage: String {
        switch self {
        case .high: "checkmark.seal.fill"
        case .medium: "exclamationmark.triangle.fill"
        case .low: "questionmark.circle.fill"
        }
    }
}

struct AnalysisConfidence: Codable, Hashable, Sendable {
    var level: ConfidenceLevel
    var score: Double?
    var reason: String

    var isLow: Bool { level == .low }

    static let unknown = AnalysisConfidence(
        level: .low,
        score: nil,
        reason: "The dosage section could not be read clearly."
    )
}

enum AnalysisState: Equatable, Sendable {
    case idle
    case loading(AnalysisPhase)
    case success
    case failed(String)
    case cancelled

    enum AnalysisPhase: String, Sendable {
        case reviewingText = "Reviewing label text"
        case simplifyingDosage = "Simplifying dosage"
        case buildingCard = "Building instruction card"
    }
}
