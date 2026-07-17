import XCTest
@testable import MedsPlain

final class PromptBuilderTests: XCTestCase {
    func testBuildPromptIncludesOCRText() {
        let builder = PromptBuilder()
        let prompt = builder.buildPrompt(ocrText: "Take 1 tablet every 6 hours", localeIdentifier: "en_US")

        XCTAssertTrue(prompt.contains("Take 1 tablet every 6 hours"))
        XCTAssertTrue(prompt.contains("en_US"))
        XCTAssertTrue(prompt.contains("Do not invent dose amount"))
    }

    func testBuildPromptIncludesSafetyRules() {
        let builder = PromptBuilder()
        let prompt = builder.buildPrompt(ocrText: "Ibuprofen 200 mg", localeIdentifier: "en_US")

        XCTAssertTrue(prompt.contains("Do not diagnose"))
        XCTAssertTrue(prompt.contains("pharmacist"))
    }
}
