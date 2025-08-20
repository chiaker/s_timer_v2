import SwiftUI

struct SequencesListView: View {
    @EnvironmentObject var sequenceStore: SequenceStore
    @State private var showingAddSequence = false
    @State private var showBanner = true
    @State private var confettiTrigger = 0

    var body: some View {
        NavigationView {
            ZStack {
                VStack {
                    // Баннер с ДР
                    if showBanner {
                        Text("Бери вес больше!")
                            .font(.headline)
                            .padding()
                            .background(Color.yellow.opacity(0.2))
                            .cornerRadius(12)
                            .padding(.top)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .onAppear {
                                // Убираем баннер через 4 секунды
                                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                                    withAnimation {
                                        showBanner = false
                                    }
                                }
                                // Запускаем конфетти один раз при появлении
//                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                                    confettiTrigger += 1
//                                }
                            }
                    }
                    
                    // Список тренировок
                    List {
                        ForEach(sequenceStore.sequences) { sequence in
                            NavigationLink(destination: PlayerView(viewModel: PlayerViewModel(sequence: sequence))) {
                                SequenceRowView(sequence: sequence)
                            }
                        }
                        .onDelete(perform: deleteSequences)
                    }
                    .navigationTitle("Тренировки")
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button(action: {
                                showingAddSequence = true
                            }) {
                                Image(systemName: "plus")
                            }
                        }
                    }
                    .sheet(isPresented: $showingAddSequence) {
                        NavigationView {
                            SequenceEditorView(sequence: TimerSequence(name: "", steps: [])) { updatedSequence in
                                sequenceStore.addSequence(updatedSequence)
                            }
                        }
                    }
                }
                
                // Конфетти через твой View+ConfettiCannon.swift
//                Color.clear
//                    .confettiCannon(
//                        trigger: $confettiTrigger,
//                        num: 50,
//                        confettis: ConfettiType.allCases,
//                        colors: [.red, .green, .blue, .yellow, .pink, .orange],
//                        confettiSize: 12,
//                        radius: 300,
//                        repetitions: 1
//                    )
            }
        }
    }
    
    private func deleteSequences(offsets: IndexSet) {
        sequenceStore.deleteSequences(at: offsets)
    }
}
// MARK: - Ряд в списке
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
                    ForEach(Array(sequence.steps.prefix(5).enumerated()), id: \.element.id) { _, step in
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
