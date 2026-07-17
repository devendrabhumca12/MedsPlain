import SwiftUI

struct TutorialStep: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let systemImage: String
    let tip: String?
}

struct TutorialView: View {
    let onFinish: () -> Void

    @State private var currentStep = 0

    private let steps: [TutorialStep] = [
        TutorialStep(
            id: 0,
            title: "Scan the dosage section",
            detail: "Photograph or import the part of the label that shows dose, frequency, and warnings.",
            systemImage: "camera.viewfinder",
            tip: "Move closer and keep the dosage text in focus."
        ),
        TutorialStep(
            id: 1,
            title: "Review the extracted text",
            detail: "MedsPlain reads the label on your iPhone. Correct any OCR mistakes before simplifying.",
            systemImage: "text.viewfinder",
            tip: "Only the text you confirm is sent to on-device AI."
        ),
        TutorialStep(
            id: 2,
            title: "Get a plain instruction card",
            detail: "Apple Intelligence turns dense label language into dose, timing, warnings, and confidence.",
            systemImage: "doc.text.fill",
            tip: "If the label is unclear, MedsPlain asks you to check with your pharmacist."
        ),
        TutorialStep(
            id: 3,
            title: "Save or share locally",
            detail: "Keep instruction cards on this iPhone or share them through the system share sheet.",
            systemImage: "square.and.arrow.up",
            tip: "Nothing is uploaded. No account required."
        )
    ]

    private var isLastStep: Bool { currentStep == steps.count - 1 }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                TabView(selection: $currentStep) {
                    ForEach(steps) { step in
                        stepPage(step)
                            .tag(step.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentStep)

                pageIndicator
                    .padding(.top, 8)

                actionButtons
                    .padding(20)
            }
            .navigationTitle("How It Works")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func stepPage(_ step: TutorialStep) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: step.systemImage)
                    .font(.system(size: 56))
                    .foregroundStyle(Color.accentColor)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
                    .accessibilityHidden(true)

                Text("Step \(step.id + 1) of \(steps.count)")
                    .font(MPTypography.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityAddTraits(.isHeader)

                Text(step.title)
                    .font(MPTypography.heroTitle)
                    .accessibilityAddTraits(.isHeader)

                Text(step.detail)
                    .font(MPTypography.body)
                    .foregroundStyle(.secondary)

                if let tip = step.tip {
                    Label(tip, systemImage: "lightbulb.fill")
                        .font(MPTypography.caption)
                        .foregroundStyle(.secondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.accentColor.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                if step.id == steps.count - 1 {
                    Text("MedsPlain rephrases visible label text. It is not medical advice.")
                        .font(MPTypography.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(steps) { step in
                Circle()
                    .fill(step.id == currentStep ? Color.accentColor : Color(.tertiaryLabel))
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityLabel("Step \(currentStep + 1) of \(steps.count)")
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            if currentStep > 0 {
                Button("Back") {
                    currentStep -= 1
                }
                .buttonStyle(MPSecondaryButtonStyle())
            }

            Button(isLastStep ? "Start Scanning" : "Next") {
                if isLastStep {
                    onFinish()
                } else {
                    currentStep += 1
                }
            }
            .buttonStyle(MPButtonStyle())
        }
    }
}

#Preview {
    TutorialView(onFinish: {})
}
