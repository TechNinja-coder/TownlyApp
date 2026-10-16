import Foundation
import Supabase

private struct NoopAuthStorage: AuthLocalStorage {
    func store(key: String, value: Data) throws {}
    func retrieve(key: String) throws -> Data? { nil }
    func remove(key: String) throws {}
}

enum SupabaseConfiguration {
    static let baseURL = "https://uxbbvpvstlkrchsdbwdw.supabase.co"
    static let key = "sb_publishable_QaKlhSkNag_d1S27QxT5rw_4uFl6sjb"

    static func makeClient() throws -> SupabaseClient {
        guard
            let url = URL(string: baseURL),
            url.host != "YOUR_PROJECT_ID.supabase.co",
            key != "YOUR_SUPABASE_ANON_KEY"
        else {
            throw ConfigurationError.missingCredentials
        }

        #if DEBUG
        print("Supabase connection — URL: \(url), key: \(key)")
        #endif

        return SupabaseClient(
            supabaseURL: url,
            supabaseKey: key,
            options: SupabaseClientOptions(
                auth: SupabaseClientOptions.AuthOptions(storage: NoopAuthStorage())
            )
        )
    }

    private enum ConfigurationError: LocalizedError {
        case missingCredentials

        var errorDescription: String? {
            "Add your Supabase project URL and anon key to SupabaseConfiguration."
        }
    }
}

