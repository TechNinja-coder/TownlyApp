import Foundation
import Supabase

private final class UserDefaultsAuthStorage: AuthLocalStorage {
    private let suiteName = "TownlySupabaseAuth"

    private var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    func store(key: String, value: Data) throws {
        defaults.set(value, forKey: key)
    }

    func retrieve(key: String) throws -> Data? {
        defaults.data(forKey: key)
    }

    func remove(key: String) throws {
        defaults.removeObject(forKey: key)
    }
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
                auth: SupabaseClientOptions.AuthOptions(
                    storage: UserDefaultsAuthStorage(),
                    emitLocalSessionAsInitialSession: true
                )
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

