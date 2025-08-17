import SwiftUI

@main
struct TimerSequencesApp: App {
    @StateObject private var store = SequenceStore()
    var body: some Scene {
        WindowGroup {
            SequencesListView()
                .environmentObject(store)
        }
    }
}


