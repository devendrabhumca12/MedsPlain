import Foundation

struct PromptBuilder: Sendable {
    func buildPrompt(ocrText: String, localeIdentifier: String) -> String {
        let trimmed = ocrText.trimmingCharacters(in: .whitespacesAndNewlines)
        return """
        Convert this medicine label dosage text into a plain instruction card.
        Locale: \(localeIdentifier)

        Rules:
        - Rephrase only what is supported by the label text.
        - Do not diagnose, recommend treatment, or change dosage.
        - Do not invent dose amount, frequency, route, or warnings.
        - If dosage is incomplete, contradictory, or unclear, set confidence to low.
        - Add questions for a pharmacist only when the text is ambiguous.
        - Include a retake suggestion when the label is blurry or incomplete.

        Label text:
        \(trimmed)
        """
    }

    static let sessionInstructions = """
    You are a medicine label readability assistant.
    Turn dense dosage text into plain language supported only by the provided label text.
    Never provide medical advice.
    Never invent dosage details.
    When uncertain, lower confidence and suggest checking with a pharmacist.
    """
}
