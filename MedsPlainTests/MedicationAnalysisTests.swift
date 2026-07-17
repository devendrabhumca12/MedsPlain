import XCTest
@testable import MedsPlain

final class MedicationAnalysisTests: XCTestCase {
    func testRequiresPharmacistCheckWhenLowConfidence() {
        let analysis = MedicationAnalysis(
            plainSummary: "Unclear dosage",
            doseAmount: "1 tablet",
            frequency: "Every 6 hours",
            sourceText: "Take 1 tablet",
            confidence: AnalysisConfidence(level: .low, score: 0.3, reason: "Blurry label")
        )

        XCTAssertTrue(analysis.requiresPharmacistCheck)
    }

    func testRequiresPharmacistCheckWhenDosageMissing() {
        let analysis = MedicationAnalysis(
            plainSummary: "Dosage unclear",
            doseAmount: "",
            frequency: "",
            sourceText: "See package insert",
            confidence: AnalysisConfidence(level: .high, score: 0.9, reason: "Clear text but no dosage")
        )

        XCTAssertTrue(analysis.requiresPharmacistCheck)
        XCTAssertFalse(analysis.hasActionableDosage)
    }

    func testHasActionableDosageWhenComplete() {
        let analysis = SampleData.plainCard
        XCTAssertTrue(analysis.hasActionableDosage)
        XCTAssertFalse(analysis.requiresPharmacistCheck)
    }
}
