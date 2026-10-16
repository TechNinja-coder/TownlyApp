//
//  ConfigurationError.swift
//  MyApp
//
//  Created by Sanjith Sridharan on 10/15/26.
//

enum SupabaseConfiguration {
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
            options: .init(
                db: .init(schema: "public"),
                auth: .init(emitLocalSessionAsInitialSession: true)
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
}
