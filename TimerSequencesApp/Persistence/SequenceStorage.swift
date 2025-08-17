import Foundation

protocol SequenceStorageProtocol {
    func loadSequences() throws -> [TimerSequence]
    func saveSequences(_ sequences: [TimerSequence]) throws
}

final class SequenceStorage: SequenceStorageProtocol {
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(filename: String = "sequences.json") {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.fileURL = documents.appendingPathComponent(filename)
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        self.encoder.dateEncodingStrategy = .iso8601
        self.decoder.dateDecodingStrategy = .iso8601
    }

    func loadSequences() throws -> [TimerSequence] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return []
        }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode([TimerSequence].self, from: data)
    }

    func saveSequences(_ sequences: [TimerSequence]) throws {
        let data = try encoder.encode(sequences)
        try data.write(to: fileURL, options: [.atomic])
    }
}


