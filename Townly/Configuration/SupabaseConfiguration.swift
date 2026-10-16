import Foundation
import Supabase

private final class MemoryAuthStorage: AuthLocalStorage {
    private let lock = NSLock()
    private var values: [String: Data] = [:]

    func store(key: String, value: Data) throws {
        lock.lock()
        defer { lock.unlock() }
        values[key] = value
    }

    func retrieve(key: String) throws -> Data? {
        lock.lock()
        defer { lock.unlock() }
        return values[key]
    }

    func remove(key: String) throws {
        lock.lock()
        defer { lock.unlock() }
        values.removeValue(forKey: key)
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
                auth: SupabaseClientOptions.AuthOptions(storage: MemoryAuthStorage())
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

