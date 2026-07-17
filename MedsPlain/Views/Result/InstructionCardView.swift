import SwiftUI

struct InstructionCardView: View {
    let analysis: MedicationAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let medicineName = analysis.medicineName {
                Text(medicineName)
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
            }

            Text(analysis.plainSummary)
                .font(MPTypography.summary)
                .accessibilitySortPriority(100)

            ConfidenceView(confidence: analysis.confidence)

            if analysis.requiresPharmacistCheck {
                pharmacistBanner
            }

            dosageSection
            timingSection
            warningsSection
            pharmacistQuestionsSection
            sourceTextSection

            if let retake = analysis.retakeSuggestion {
                retakeSection(retake)
            }

            disclaimerSection
        }
    }

    private var pharmacistBanner: some View {
        Label("Check with your pharmacist before relying on this card.", systemImage: "cross.case.fill")
            .font(MPTypography.caption)
            .foregroundStyle(.orange)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityAddTraits(.isStaticText)
    }

    private var dosageSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            MPSectionHeader(title: "Dosage", systemImage: "pills.fill")
            dosageRow(title: "Amount", value: analysis.doseAmount, fallback: "Unclear on label")
            dosageRow(title: "Frequency", value: analysis.frequency, fallback: "Unclear on label")
            if let route = analysis.route {
                dosageRow(title: "Route", value: route, fallback: "")
            }
        }
    }

    private var timingSection: some View {
        Group {
            if !analysis.timingNotes.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    MPSectionHeader(title: "Timing", systemImage: "clock.fill")
                    ForEach(analysis.timingNotes, id: \.self) { note in
                        Text("• \(note)")
                            .font(MPTypography.body)
                    }
                }
            }
        }
    }

    private var warningsSection: some View {
        Group {
            if !analysis.warnings.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    MPSectionHeader(title: "Warnings", systemImage: "exclamationmark.triangle.fill")
                    ForEach(analysis.warnings, id: \.self) { warning in
                        Text("• \(warning)")
                            .font(MPTypography.body)
                            .foregroundStyle(.primary)
                    }
                }
            }
        }
    }

    private var pharmacistQuestionsSection: some View {
        Group {
            if !analysis.questionsForPharmacist.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    MPSectionHeader(title: "Ask Your Pharmacist", systemImage: "questionmark.circle.fill")
                    ForEach(analysis.questionsForPharmacist, id: \.self) { question in
                        Text("• \(question)")
                            .font(MPTypography.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var sourceTextSection: some View {
        DisclosureGroup("Original label text") {
            Text(analysis.sourceText)
                .font(MPTypography.caption)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
        .font(MPTypography.sectionTitle)
        .mpCard()
    }

    private var disclaimerSection: some View {
        Text("MedsPlain rephrases visible label text. It is not medical advice. Always follow your pharmacist or clinician.")
            .font(MPTypography.caption)
            .foregroundStyle(.secondary)
            .accessibilityAddTraits(.isStaticText)
    }

    private func dosageRow(title: String, value: String, fallback: String) -> some View {
        let displayValue = value.isEmpty ? fallback : value
        return VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(MPTypography.caption)
                .foregroundStyle(.secondary)
            Text(displayValue)
                .font(MPTypography.dosage)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .mpCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(displayValue)")
    }

    private func retakeSection(_ suggestion: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            MPSectionHeader(title: "Retake Tip", systemImage: "camera.viewfinder")
            Text(suggestion)
                .font(MPTypography.body)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ScrollView {
        InstructionCardView(analysis: SampleData.plainCard)
            .padding()
    }
}
