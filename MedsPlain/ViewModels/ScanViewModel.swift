import Foundation
import UIKit

@MainActor
@Observable
final class ScanViewModel {
    private let environment: AppEnvironment

    var recentCard: SavedMedicationCard?
    var modelAvailabilityMessage: String = ""
    var cameraPermissionDenied = false
    var isLoadingRecent = false

    init(environment: AppEnvironment) {
        self.environment = environment
        refreshAvailability()
    }

    func refreshAvailability() {
        let state = environment.modelAvailabilityService.currentState()
        modelAvailabilityMessage = environment.modelAvailabilityService.userFacingMessage(for: state)
    }

    func loadRecentCard() async {
        isLoadingRecent = true
        defer { isLoadingRecent = false }

        do {
            recentCard = try await environment.storageService.fetchAll().first
        } catch {
            MPLogger.storage.error("Failed to load recent card: \(error.localizedDescription)")
            recentCard = nil
        }
    }

    func prepareImageData(from image: UIImage) -> Data? {
        environment.imagePreprocessor.preprocess(image)
    }

    func prewarmAI() async {
        await environment.aiService.prewarm()
    }
}
