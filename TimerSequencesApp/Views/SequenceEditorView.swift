import SwiftUI

struct SequenceEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var workingCopy: TimerSequence
    var onSave: (TimerSequence) -> Void

    init(sequence: TimerSequence, onSave: @escaping (TimerSequence) -> Void) {
        self._workingCopy = State(initialValue: sequence)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Название") {
                    TextField("Название тренировки", text: $workingCopy.name)
                }

                Section("Шаги") {
                    ForEach($workingCopy.steps) { $step in
                        StepRow(step: $step)
                    }
                    .onDelete { indexes in
                        workingCopy.steps.remove(atOffsets: indexes)
                    }
                    .onMove { from, to in
                        workingCopy.steps.move(fromOffsets: from, toOffset: to)
                    }

                    Button {
                        workingCopy.steps.append(TimerStep(title: "", durationSeconds: 0))
                    } label: {
                        Label("Добавить шаг", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("Редактор")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сохранить") {
                        onSave(workingCopy)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
    }
}

private struct StepRow: View {
    @Binding var step: TimerStep
    @State private var minutes: Int = 0
    @State private var seconds: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Название шага", text: Binding(
                get: { step.title },
                set: { step.title = $0 }
            ))

            HStack {
                Picker("Мин", selection: Binding(
                    get: { step.durationSeconds / 60 },
                    set: { newM in
                        let s = step.durationSeconds % 60
                        step.durationSeconds = max(0, newM * 60 + s)
                    }
                )) {
                    ForEach(0..<181, id: \.self) { m in
                        Text("\(m)")
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 80, height: 100)
                Text(":")
                Picker("Сек", selection: Binding(
                    get: { step.durationSeconds % 60 },
                    set: { newS in
                        let m = step.durationSeconds / 60
                        step.durationSeconds = max(0, m * 60 + newS)
                    }
                )) {
                    ForEach(0..<60, id: \.self) { s in
                        Text("\(s)")
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 80, height: 100)
                ColorPicker("", selection: Binding(
                    get: { Color(hex: step.colorHex) },
                    set: { newColor in
                        step.colorHex = newColor.toHex()
                    }
                ))
            }
        }
    }
}

 


