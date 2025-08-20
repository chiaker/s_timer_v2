import SwiftUI

struct SequenceEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var workingCopy: TimerSequence
    let onSave: (TimerSequence) -> Void

    init(sequence: TimerSequence, onSave: @escaping (TimerSequence) -> Void) {
        self._workingCopy = State(initialValue: sequence)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Название") {
                    TextField("Название тренировки", text: $workingCopy.name)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.sentences)
                }

                Section {
                    ForEach($workingCopy.steps) { $step in
                        StepRow(step: $step)
                    }
                    .onDelete { indices in
                        workingCopy.steps.remove(atOffsets: indices)
                    }
                    .onMove { from, to in
                        workingCopy.steps.move(fromOffsets: from, toOffset: to)
                    }
                    Button {
                        workingCopy.steps.append(TimerStep(title: "", durationSeconds: 0))
                    } label: {
                        Label("Добавить шаг", systemImage: "plus")
                    }
                } header: {
                    Text("Шаги")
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
                    .disabled(workingCopy.steps.isEmpty)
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

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Название шага", text: $step.title)
                .disableAutocorrection(true)
                .textInputAutocapitalization(.sentences)
            HStack(spacing: 4) {
                Picker("Мин", selection: Binding(
                    get: { step.durationSeconds / 60 },
                    set: { newM in step.durationSeconds = max(0, newM * 60 + step.durationSeconds % 60) }
                )) {
                    ForEach(0..<181, id: \.self) { m in Text("\(m)") }
                }
                .pickerStyle(.wheel)
                .frame(width: 60, height: 80)
                Text(":")
                Picker("Сек", selection: Binding(
                    get: { step.durationSeconds % 60 },
                    set: { newS in step.durationSeconds = max(0, (step.durationSeconds / 60) * 60 + newS) }
                )) {
                    ForEach(0..<60, id: \.self) { s in Text("\(s)") }
                }
                .pickerStyle(.wheel)
                .frame(width: 60, height: 80)
                ColorPicker("", selection: Binding(
                    get: { Color(hex: step.colorHex) },
                    set: { step.colorHex = $0.toHex() }
                ))
                .labelsHidden()
            }
        }
    }
}
