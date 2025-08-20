import SwiftUI

struct SequencesListView: View {
    @EnvironmentObject var sequenceStore: SequenceStore
    @State private var showingAddSequence = false
    @State private var editingSequence: TimerSequence? = nil
    @State private var showBanner = true

    var body: some View {
        NavigationView {
            ZStack {
                VStack {
                    if showBanner {
                        Text("Бери вес больше!")
                            .font(.headline)
                            .padding()
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(12)
                            .padding(.top)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onAppear {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                                    withAnimation { showBanner = false }
                                }
                            }
                    }
                    List {
                        ForEach(sequenceStore.sequences) { sequence in
                            NavigationLink(destination: PlayerView(viewModel: PlayerViewModel(sequence: sequence))) {
                                SequenceRowView(sequence: sequence)
                                    .contextMenu {
                                        Button("Редактировать") {
                                            editingSequence = sequence
                                        }
                                    }
                            }
                        }
                        .onDelete(perform: deleteSequences)
                    }
                    .navigationTitle("Тренировки")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: { showingAddSequence = true }) {
                                Image(systemName: "plus")
                            }
                        }
                    }
                    .sheet(isPresented: $showingAddSequence) {
                        SequenceEditorView(sequence: TimerSequence(name: "", steps: [])) { updatedSequence in
                            sequenceStore.addSequence(updatedSequence)
                        }
                    }
                    .sheet(item: $editingSequence) { sequence in
                        SequenceEditorView(sequence: sequence) { updatedSequence in
                            sequenceStore.updateSequence(updatedSequence)
                        }
                    }
                }
            }
        }
    }

    private func deleteSequences(offsets: IndexSet) {
        sequenceStore.deleteSequences(at: offsets)
    }
}

struct SequenceRowView: View {
    let sequence: TimerSequence

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(sequence.name.isEmpty ? "Без названия" : sequence.name)
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                Text("\(sequence.steps.count) шагов")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if !sequence.steps.isEmpty {
                HStack(spacing: 4) {
                    ForEach(Array(sequence.steps.prefix(5)), id: \.id) { step in
                        Circle()
                            .fill(Color(hex: step.colorHex))
                            .frame(width: 8, height: 8)
                    }
                    if sequence.steps.count > 5 {
                        Text("+\(sequence.steps.count - 5)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
