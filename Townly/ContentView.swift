import SwiftUI

struct ContentView: View {
    @State private var hasEnteredTownly = false

    var body: some View {
        if hasEnteredTownly {
            ReportsHomeView()
        } else {
            WelcomeView {
                hasEnteredTownly = true
            }
        }
    }
}

#Preview {
    ContentView()
}
