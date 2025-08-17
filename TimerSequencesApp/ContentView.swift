import SwiftUI

struct ContentView: View {
    @StateObject private var store = SequenceStore()
    var body: some View {
        SequencesListView()
            .environmentObject(store)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}


