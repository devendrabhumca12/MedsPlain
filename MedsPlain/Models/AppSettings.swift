import Foundation

struct AppSettings: Codable, Equatable, Sendable {
    var keepOriginalPhotos: Bool
    var hasSeenPrivacyIntro: Bool
    var hasSeenTutorial: Bool

    static let `default` = AppSettings(
        keepOriginalPhotos: true,
        hasSeenPrivacyIntro: false,
        hasSeenTutorial: false
    )
}
