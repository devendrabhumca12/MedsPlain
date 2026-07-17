import Foundation

enum SampleData {
    static let denseLabelText = """
    IBUPROFEN 200 MG TABLETS
    DOSAGE: Adults and children 12 years and over: take 1 tablet every 4 to 6 hours while symptoms persist.
    Do not exceed 6 tablets in 24 hours unless directed by a doctor.
    Take with food or milk if stomach upset occurs.
    """

    static let plainCard = MedicationAnalysis(
        medicineName: "Ibuprofen 200 mg tablets",
        plainSummary: "Take 1 tablet every 4 to 6 hours while symptoms last, with food or milk if needed.",
        doseAmount: "1 tablet (200 mg)",
        frequency: "Every 4 to 6 hours while symptoms persist",
        route: "Oral",
        timingNotes: ["Take with food or milk if stomach upset occurs"],
        warnings: ["Do not exceed 6 tablets in 24 hours unless directed by a doctor"],
        questionsForPharmacist: [],
        sourceText: denseLabelText,
        confidence: AnalysisConfidence(level: .high, score: 0.92, reason: "Dosage and timing were clearly visible on the label.")
    )
}
