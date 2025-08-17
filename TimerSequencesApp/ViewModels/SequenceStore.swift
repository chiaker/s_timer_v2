import Foundation
import Combine

final class SequenceStore: ObservableObject {
    @Published private(set) var sequences: [TimerSequence] = []

    private let storage: SequenceStorageProtocol
    private var autosaveCancellable: AnyCancellable?

    init(storage: SequenceStorageProtocol = SequenceStorage()) {
        self.storage = storage
        load()
        autosaveCancellable = $sequences
            .debounce(for: .milliseconds(400), scheduler: DispatchQueue.main)
            .sink { [weak self] newValue in
                try? self?.storage.saveSequences(newValue)
            }
    }

    func load() {
        if let loaded = try? storage.loadSequences() {
            sequences = loaded
        } else {
            sequences = []
        }
    }

    func createSequence(name: String = "") -> TimerSequence {
        let sequence = TimerSequence(name: name, steps: [])
        sequences.insert(sequence, at: 0)
        return sequence
    }

    func updateSequence(_ sequence: TimerSequence) {
        guard let index = sequences.firstIndex(where: { $0.id == sequence.id }) else { return }
        var updated = sequence
        updated.updatedAt = Date()
        sequences[index] = updated
    }

    func deleteSequences(at offsets: IndexSet) {
        sequences.remove(atOffsets: offsets)
    }

    func moveSequences(from source: IndexSet, to destination: Int) {
        sequences.move(fromOffsets: source, toOffset: destination)
    }
    
    func addSequence(_ sequence: TimerSequence) {
        sequences.insert(sequence, at: 0)
    }
}


