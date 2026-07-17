import SwiftUI

struct RootView: View {
    @State private var environment = AppEnvironment()
    @State private var scanViewModel: ScanViewModel?
    @State private var savedViewModel: SavedCardsViewModel?
    @State private var navigationPath: [AppRoute] = []
    @State private var activeSheet: AppSheet?

    var body: some View {
        TabView {
            NavigationStack(path: $navigationPath) {
                ScanView(
                    viewModel: scanViewModel ?? ScanViewModel(environment: environment),
                    navigationPath: $navigationPath,
                    activeSheet: $activeSheet
                )
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
            }
            .tabItem {
                Label("Scan", systemImage: "camera")
            }

            NavigationStack(path: $navigationPath) {
                SavedCardsView(
                    viewModel: savedViewModel ?? SavedCardsViewModel(environment: environment),
                    navigationPath: $navigationPath,
                    activeSheet: $activeSheet
                )
                .navigationDestination(for: AppRoute.self) { route in
                    destination(for: route)
                }
            }
            .tabItem {
                Label("Saved", systemImage: "tray.full")
            }
        }
        .onAppear {
            if scanViewModel == nil {
                scanViewModel = ScanViewModel(environment: environment)
            }
            if savedViewModel == nil {
                savedViewModel = SavedCardsViewModel(environment: environment)
            }

            presentOnboardingIfNeeded()
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .settings:
                SettingsView(
                    viewModel: SettingsViewModel(environment: environment),
                    onShowTutorial: { activeSheet = .tutorial }
                )
            case .privacyIntro:
                PrivacyIntroView {
                    var settings = environment.settingsService.load()
                    settings.hasSeenPrivacyIntro = true
                    environment.settingsService.save(settings)
                    if settings.hasSeenTutorial {
                        activeSheet = nil
                    } else {
                        activeSheet = .tutorial
                    }
                }
            case .tutorial:
                TutorialView {
                    var settings = environment.settingsService.load()
                    settings.hasSeenTutorial = true
                    environment.settingsService.save(settings)
                    activeSheet = nil
                }
            }
        }
    }

    private func presentOnboardingIfNeeded() {
        let settings = environment.settingsService.load()
        if !settings.hasSeenPrivacyIntro {
            activeSheet = .privacyIntro
        } else if !settings.hasSeenTutorial {
            activeSheet = .tutorial
        }
    }

    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .ocrReview(let imageData):
            OCRReviewView(
                viewModel: OCRReviewViewModel(environment: environment, imageData: imageData),
                navigationPath: $navigationPath
            )
        case .analysis(let imageData, let reviewedText):
            AnalysisView(
                viewModel: AnalysisViewModel(
                    environment: environment,
                    imageData: imageData,
                    reviewedText: reviewedText
                ),
                navigationPath: $navigationPath
            )
        case .result(let analysis, let imageData, let savedCard):
            ResultView(
                viewModel: ResultViewModel(
                    environment: environment,
                    analysis: analysis,
                    imageData: imageData,
                    savedCard: savedCard
                ),
                navigationPath: $navigationPath
            )
        case .savedDetail(let card):
            ResultView(
                viewModel: ResultViewModel(
                    environment: environment,
                    analysis: card.analysis,
                    imageData: nil,
                    savedCard: card
                ),
                navigationPath: $navigationPath
            )
        }
    }
}

#Preview {
    RootView()
}
