import Foundation

@MainActor
@Observable
final class SavedCardsViewModel {
    private let environment: AppEnvironment

    var cards: [SavedMedicationCard] = []
    var searchText = ""
    var isLoading = false
    var errorState: ErrorState?

    var filteredCards: [SavedMedicationCard] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return cards }

        return cards.filter { card in
            card.name.localizedCaseInsensitiveContains(query)
                || card.analysis.plainSummary.localizedCaseInsensitiveContains(query)
                || (card.analysis.medicineName?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    init(environment: AppEnvironment) {
        self.environment = environment
    }

    func load() async {
        isLoading = true
        errorState = nil
        defer { isLoading = false }

        do {
            cards = try await environment.storageService.fetchAll()
            await cleanupOrphanedImages()
        } catch {
            errorState = ErrorState.from(error)
            cards = []
        }
    }

    func delete(card: SavedMedicationCard) async {
        do {
            if let identifier = card.imageLocalIdentifier {
                await environment.imageStore.delete(identifier: identifier)
            }
            try await environment.storageService.delete(id: card.id)
            cards.removeAll { $0.id == card.id }
            Haptics.selection()
        } catch {
            errorState = ErrorState.from(error)
        }
    }

    private func cleanupOrphanedImages() async {
        let identifiers = Set(cards.compactMap(\.imageLocalIdentifier))
        await environment.imageStore.removeOrphans(validIdentifiers: identifiers)
    }
}
