import Foundation

enum AppRoute: Hashable {
    case ocrReview(imageData: Data)
    case analysis(imageData: Data, reviewedText: String)
    case result(analysis: MedicationAnalysis, imageData: Data?, savedCard: SavedMedicationCard?)
    case savedDetail(SavedMedicationCard)
}

enum AppSheet: Identifiable {
    case settings
    case privacyIntro
    case tutorial

    var id: String {
        switch self {
        case .settings: "settings"
        case .privacyIntro: "privacy-intro"
        case .tutorial: "tutorial"
        }
    }
}
