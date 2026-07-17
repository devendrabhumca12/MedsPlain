import SwiftUI

struct SavedCardsView: View {
    @Bindable var viewModel: SavedCardsViewModel
    @Binding var navigationPath: [AppRoute]
    @Binding var activeSheet: AppSheet?

    @State private var thumbnails: [UUID: UIImage] = [:]

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading saved cards")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorState = viewModel.errorState {
                errorView(errorState)
            } else if viewModel.filteredCards.isEmpty {
                emptyView
            } else {
                listView
            }
        }
        .navigationTitle("Saved")
        .searchable(text: $viewModel.searchText, prompt: "Search medicine cards")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    activeSheet = .settings
                } label: {
                    Image(systemName: "gearshape")
                }
                .accessibilityLabel("Settings")
            }
        }
        .task {
            await viewModel.load()
            await loadThumbnails()
        }
        .refreshable {
            await viewModel.load()
            await loadThumbnails()
        }
    }

    private var listView: some View {
        List {
            ForEach(viewModel.filteredCards) { card in
                Button {
                    navigationPath.append(.savedDetail(card))
                } label: {
                    SavedCardRow(card: card, thumbnail: thumbnails[card.id])
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        Task { await viewModel.delete(card: card) }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var emptyView: some View {
        ContentUnavailableView {
            Label("No Saved Cards", systemImage: "tray")
        } description: {
            Text("Saved medicine instruction cards appear here after you scan a label.")
        }
    }

    private func errorView(_ error: ErrorState) -> some View {
        ContentUnavailableView {
            Label(error.title, systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.message)
        } actions: {
            Button("Try Again") {
                Task { await viewModel.load() }
            }
        }
    }

    private func loadThumbnails() async {
        let store = ImageStore()
        var loaded: [UUID: UIImage] = [:]
        for card in viewModel.cards {
            if let identifier = card.imageLocalIdentifier,
               let image = await store.uiImage(identifier: identifier) {
                loaded[card.id] = image
            }
        }
        thumbnails = loaded
    }
}
