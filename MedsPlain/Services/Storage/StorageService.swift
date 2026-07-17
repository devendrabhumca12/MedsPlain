import Foundation

enum StorageError: LocalizedError, Equatable {
    case cardNotFound
    case encodingFailed
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .cardNotFound:
            "The saved card could not be found."
        case .encodingFailed:
            "The card could not be saved."
        case .decodingFailed:
            "The saved card could not be read."
        }
    }
}

protocol StorageService: Sendable {
    func fetchAll() async throws -> [SavedMedicationCard]
    func fetch(id: UUID) async throws -> SavedMedicationCard?
    func save(_ card: SavedMedicationCard) async throws
    func update(_ card: SavedMedicationCard) async throws
    func delete(id: UUID) async throws
    func clearAll() async throws
}
