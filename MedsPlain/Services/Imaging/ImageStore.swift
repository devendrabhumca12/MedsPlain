import Foundation
import UIKit

actor ImageStore {
    private let directoryURL: URL
    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        self.directoryURL = base.appendingPathComponent("MedsPlain/Images", isDirectory: true)
        self.fileManager = fileManager
        try? fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }

    func save(data: Data, id: UUID) throws -> String {
        let filename = "\(id.uuidString).jpg"
        let url = directoryURL.appendingPathComponent(filename)
        try data.write(to: url, options: .atomic)
        return filename
    }

    func load(identifier: String) -> Data? {
        let url = directoryURL.appendingPathComponent(identifier)
        return try? Data(contentsOf: url)
    }

    func delete(identifier: String) {
        let url = directoryURL.appendingPathComponent(identifier)
        try? fileManager.removeItem(at: url)
    }

    func deleteAll() {
        guard let files = try? fileManager.contentsOfDirectory(at: directoryURL, includingPropertiesForKeys: nil) else {
            return
        }
        files.forEach { try? fileManager.removeItem(at: $0) }
    }

    func removeOrphans(validIdentifiers: Set<String>) {
        guard let files = try? fileManager.contentsOfDirectory(at: directoryURL, includingPropertiesForKeys: nil) else {
            return
        }

        for file in files where !validIdentifiers.contains(file.lastPathComponent) {
            try? fileManager.removeItem(at: file)
        }
    }
}

extension ImageStore {
    func uiImage(identifier: String) -> UIImage? {
        guard let data = load(identifier: identifier) else { return nil }
        return UIImage(data: data)
    }
}
