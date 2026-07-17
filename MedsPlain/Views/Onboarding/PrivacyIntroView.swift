import SwiftUI

struct PrivacyIntroView: View {
    let onContinue: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Image(systemName: "pills.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.accentColor)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)

                    Text("Plain medicine instructions, kept private")
                        .font(MPTypography.heroTitle)
                        .accessibilityAddTraits(.isHeader)

                    Text("MedsPlain turns dense dosage text into a readable card. Your label photos and health-related text stay on this iPhone.")
                        .font(MPTypography.body)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        featureRow("On-device OCR and Apple Intelligence")
                        featureRow("No cloud AI, accounts, or tracking")
                        featureRow("Not medical advice — confirm with your pharmacist")
                    }
                    .mpCard()

                    Text("MedsPlain rephrases visible label text. It does not diagnose, recommend treatment, or change dosage.")
                        .font(MPTypography.caption)
                        .foregroundStyle(.secondary)

                    Button("Get Started") {
                        onContinue()
                    }
                    .buttonStyle(MPButtonStyle())
                }
                .padding(20)
            }
            .navigationTitle("Welcome")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func featureRow(_ text: String) -> some View {
        Label(text, systemImage: "checkmark.circle.fill")
            .font(MPTypography.body)
    }
}

#Preview {
    PrivacyIntroView(onContinue: {})
}
