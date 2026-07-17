import Foundation
import SwiftData

@MainActor
final class AppEnvironment {
    let aiService: any MedicationAIService
    let ocrService: any OCRService
    let storageService: any StorageService
    let settingsService: any SettingsService
    let modelAvailabilityService: any ModelAvailabilityServiceProtocol
    let imagePreprocessor: ImagePreprocessor
    let imageStore: ImageStore

    init(
        aiService: any MedicationAIService = FoundationModelsMedicationService(),
        ocrService: any OCRService = VisionOCRService(),
        storageService: (any StorageService)? = nil,
        settingsService: any SettingsService = UserDefaultsSettingsService(),
        modelAvailabilityService: any ModelAvailabilityServiceProtocol = ModelAvailabilityService(),
        imagePreprocessor: ImagePreprocessor = ImagePreprocessor(),
        imageStore: ImageStore = ImageStore()
    ) {
        self.aiService = aiService
        self.ocrService = ocrService
        self.storageService = storageService ?? (try! SwiftDataStorageService())
        self.settingsService = settingsService
        self.modelAvailabilityService = modelAvailabilityService
        self.imagePreprocessor = imagePreprocessor
        self.imageStore = imageStore
    }
}
