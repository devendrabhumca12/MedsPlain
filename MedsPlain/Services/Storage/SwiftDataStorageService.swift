import Foundation
import SwiftData

@Model
final class SavedMedicationCardRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var analysisData: Data
    var imageLocalIdentifier: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        analysisData: Data,
        imageLocalIdentifier: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.analysisData = analysisData
        self.imageLocalIdentifier = imageLocalIdentifier
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@MainActor
final class SwiftDataStorageService: StorageService {
    private let modelContainer: ModelContainer
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    convenience init() throws {
        let schema = Schema([SavedMedicationCardRecord.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        self.init(modelContainer: container)
    }

    func fetchAll() async throws -> [SavedMedicationCard] {
        let context = modelContainer.mainContext
        let descriptor = FetchDescriptor<SavedMedicationCardRecord>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        let records = try context.fetch(descriptor)
        return try records.map(mapRecord)
    }

    func fetch(id: UUID) async throws -> SavedMedicationCard? {
        let context = modelContainer.mainContext
        var descriptor = FetchDescriptor<SavedMedicationCardRecord>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        guard let record = try context.fetch(descriptor).first else { return nil }
        return try mapRecord(record)
    }

    func save(_ card: SavedMedicationCard) async throws {
        let context = modelContainer.mainContext
        let data = try encode(card.analysis)
        let record = SavedMedicationCardRecord(
            id: card.id,
            name: card.name,
            analysisData: data,
            imageLocalIdentifier: card.imageLocalIdentifier,
            createdAt: card.createdAt,
            updatedAt: card.updatedAt
        )
        context.insert(record)
        try context.save()
    }

    func update(_ card: SavedMedicationCard) async throws {
        let context = modelContainer.mainContext
        var descriptor = FetchDescriptor<SavedMedicationCardRecord>(
            predicate: #Predicate { $0.id == card.id }
        )
        descriptor.fetchLimit = 1
        guard let record = try context.fetch(descriptor).first else {
            throw StorageError.cardNotFound
        }

        record.name = card.name
        record.analysisData = try encode(card.analysis)
        record.imageLocalIdentifier = card.imageLocalIdentifier
        record.updatedAt = .now
        try context.save()
    }

    func delete(id: UUID) async throws {
        let context = modelContainer.mainContext
        var descriptor = FetchDescriptor<SavedMedicationCardRecord>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        guard let record = try context.fetch(descriptor).first else {
            throw StorageError.cardNotFound
        }
        context.delete(record)
        try context.save()
    }

    func clearAll() async throws {
        let context = modelContainer.mainContext
        let records = try context.fetch(FetchDescriptor<SavedMedicationCardRecord>())
        records.forEach { context.delete($0) }
        try context.save()
    }

    private func encode(_ analysis: MedicationAnalysis) throws -> Data {
        do {
            return try encoder.encode(analysis)
        } catch {
            throw StorageError.encodingFailed
        }
    }

    private func mapRecord(_ record: SavedMedicationCardRecord) throws -> SavedMedicationCard {
        do {
            let analysis = try decoder.decode(MedicationAnalysis.self, from: record.analysisData)
            return SavedMedicationCard(
                id: record.id,
                name: record.name,
                analysis: analysis,
                imageLocalIdentifier: record.imageLocalIdentifier,
                createdAt: record.createdAt,
                updatedAt: record.updatedAt
            )
        } catch {
            throw StorageError.decodingFailed
        }
    }
}
