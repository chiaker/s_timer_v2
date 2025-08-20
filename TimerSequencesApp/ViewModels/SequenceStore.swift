import Foundation
import Combine

final class SequenceStore: ObservableObject {
    @Published private(set) var sequences: [TimerSequence] = []

    private let storage: SequenceStorageProtocol
    private var autosaveCancellable: AnyCancellable?
    private var lastSaved: [TimerSequence] = []

    init(storage: SequenceStorageProtocol = SequenceStorage()) {
        self.storage = storage
        load()
        autosaveCancellable = $sequences
            .debounce(for: .milliseconds(600), scheduler: DispatchQueue.main)
            .sink { [weak self] newValue in
                guard let self = self else { return }
                if self.lastSaved != newValue {
                    try? self.storage.saveSequences(newValue)
                    self.lastSaved = newValue
                }
            }
    }

    func load() {
        if let loaded = try? storage.loadSequences() {
            sequences = loaded
            lastSaved = loaded
        } else {
            sequences = []
        }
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

    func addSequence(_ sequence: TimerSequence) {
        sequences.insert(sequence, at: 0)
    }
}
