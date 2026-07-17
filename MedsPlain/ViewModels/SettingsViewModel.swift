import Foundation

@MainActor
@Observable
final class SettingsViewModel {
    private let environment: AppEnvironment

    var settings: AppSettings
    var modelAvailabilityMessage: String = ""
    var isClearing = false
    var clearError: String?

    init(environment: AppEnvironment) {
        self.environment = environment
        self.settings = environment.settingsService.load()
        refreshAvailability()
    }

    func refreshAvailability() {
        let state = environment.modelAvailabilityService.currentState()
        modelAvailabilityMessage = environment.modelAvailabilityService.userFacingMessage(for: state)
    }

    func toggleKeepPhotos(_ value: Bool) {
        settings.keepOriginalPhotos = value
        environment.settingsService.save(settings)
        Haptics.selection()
    }

    func markPrivacyIntroSeen() {
        settings.hasSeenPrivacyIntro = true
        environment.settingsService.save(settings)
    }

    func markTutorialSeen() {
        settings.hasSeenTutorial = true
        environment.settingsService.save(settings)
    }

    func clearAllData() async {
        isClearing = true
        clearError = nil
        defer { isClearing = false }

        do {
            try await environment.storageService.clearAll()
            await environment.imageStore.deleteAll()
            Haptics.success()
        } catch {
            clearError = error.localizedDescription
            Haptics.warning()
        }
    }
}
