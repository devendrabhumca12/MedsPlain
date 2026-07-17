import Foundation

protocol OCRService: Sendable {
    func extractText(from imageData: Data) async throws -> String
}
