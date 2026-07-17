import XCTest
@testable import MedsPlain

final class SettingsServiceTests: XCTestCase {
    func testDefaultSettings() {
        let suiteName = "MedsPlainTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let service = UserDefaultsSettingsService(defaults: defaults)

        let settings = service.load()
        XCTAssertFalse(settings.hasSeenPrivacyIntro)
        XCTAssertFalse(settings.hasSeenTutorial)
        XCTAssertTrue(settings.keepOriginalPhotos)
    }

    func testSaveAndLoadRoundTrip() {
        let suiteName = "MedsPlainTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        let service = UserDefaultsSettingsService(defaults: defaults)

        var settings = AppSettings.default
        settings.hasSeenPrivacyIntro = true
        settings.hasSeenTutorial = true
        settings.keepOriginalPhotos = false
        service.save(settings)

        let loaded = service.load()
        XCTAssertTrue(loaded.hasSeenPrivacyIntro)
        XCTAssertTrue(loaded.hasSeenTutorial)
        XCTAssertFalse(loaded.keepOriginalPhotos)
    }
}
