import Foundation

struct TimerStep: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var durationSeconds: Int
    var colorHex: String

    init(id: UUID = UUID(), title: String, durationSeconds: Int, colorHex: String = "#2F80ED") {
        self.id = id
        self.title = title
        self.durationSeconds = max(0, durationSeconds)
        self.colorHex = colorHex
    }
}

struct TimerSequence: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var steps: [TimerStep]
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), name: String, steps: [TimerStep]) {
        self.id = id
        self.name = name
        self.steps = steps
        let now = Date()
        self.createdAt = now
        self.updatedAt = now
    }
}

extension Array where Element == TimerSequence {
    static var sample: [TimerSequence] {
        [
            TimerSequence(
                name: "Интервалы 30/15 × 4",
                steps: [
                    TimerStep(title: "Разминка", durationSeconds: 60, colorHex: "#6FCF97"),
                    TimerStep(title: "Работа", durationSeconds: 30, colorHex: "#EB5757"),
                    TimerStep(title: "Отдых", durationSeconds: 15, colorHex: "#2D9CDB"),
                    TimerStep(title: "Работа", durationSeconds: 30, colorHex: "#EB5757"),
                    TimerStep(title: "Отдых", durationSeconds: 15, colorHex: "#2D9CDB"),
                    TimerStep(title: "Работа", durationSeconds: 30, colorHex: "#EB5757"),
                    TimerStep(title: "Отдых", durationSeconds: 15, colorHex: "#2D9CDB"),
                    TimerStep(title: "Заминка", durationSeconds: 60, colorHex: "#6FCF97")
                ]
            )
        ]
    }
}


