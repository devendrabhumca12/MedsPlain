import XCTest
@testable import MedsPlain

@MainActor
final class AnalysisViewModelTests: XCTestCase {
    func testCancellationSetsCancelledState() async {
        let environment = AppEnvironment(
            aiService: SlowMedicationAIService(),
            ocrService: VisionOCRService()
        )

        let viewModel = AnalysisViewModel(
            environment: environment,
            imageData: Data(),
            reviewedText: "Take 1 tablet every 6 hours"
        )

        viewModel.startAnalysis()
        viewModel.cancel()

        try? await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertEqual(viewModel.state, .cancelled)
    }
}

private struct SlowMedicationAIService: MedicationAIService {
    func prewarm() async {}

    func analyzeDosage(ocrText: String, localeIdentifier: String) async throws -> MedicationAnalysis {
        try await Task.sleep(nanoseconds: 2_000_000_000)
        return SampleData.plainCard
    }
}
