import SwiftUI

struct ConfidenceView: View {
    let confidence: AnalysisConfidence

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: confidence.level.systemImage)
                .foregroundStyle(confidenceColor)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(confidence.level.displayName)
                    .font(MPTypography.sectionTitle)
                Text(confidence.reason)
                    .font(MPTypography.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .mpCard()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(confidence.level.displayName). \(confidence.reason)")
    }

    private var confidenceColor: Color {
        switch confidence.level {
        case .high: .green
        case .medium: .orange
        case .low: .red
        }
    }
}
