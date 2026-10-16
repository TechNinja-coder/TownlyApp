import SwiftUI
import Supabase

struct ContentView: View {
    @State private var hasEnteredTownly = false
    @State private var isRestoringSession = true

    var body: some View {
        Group {
            if isRestoringSession {
                ProgressView()
            } else if hasEnteredTownly {
                ReportsHomeView()
            } else {
                WelcomeView {
                    completeOnboarding()
                }
            }
        }
        .task {
            await restoreSession()
        }
    }

    @MainActor
    private func completeOnboarding() {
        hasEnteredTownly = true
    }

    @MainActor
    private func restoreSession() async {
        defer { isRestoringSession = false }

        do {
            let client = try SupabaseConfiguration.makeClient()
            _ = try await client.auth.session
            hasEnteredTownly = true
        } catch {
            hasEnteredTownly = false
        }
    }
}

#Preview {
    ContentView()
}
