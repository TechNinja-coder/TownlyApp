import SwiftUI
import Supabase

struct WelcomeView: View {
    @State private var email = ""
    @State private var name = ""
    @State private var phoneNumber = ""
    @State private var hasAgreedToConsent = false
    @State private var isSubmitting = false
    @State private var errorMessage = ""
    @State private var showsError = false

    let continueToReports: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.townlyNavy, Color.townlyTeal.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    brandHeader
                        .padding(.top, 42)

                    signUpCard
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, 24)
            }
        }
        .alert("Unable to continue", isPresented: $showsError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }

    private var brandHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.townlyMint.opacity(0.22))
                    .frame(width: 76, height: 76)

                Image(systemName: "building.2.crop.circle.fill")
                    .font(.system(size: 58, weight: .medium))
                    .foregroundStyle(Color.townlyMint)
            }

            Text("Townly")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text("A quicker way to care for your neighborhood.")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.76))
        }
        .foregroundStyle(.white)
    }

    private var signUpCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Welcome in")
                .font(.title2.bold())

            Text("Add your details to get updates on your neighborhood reports.")
                .font(.subheadline)
                .foregroundStyle(Color.townlyMutedText)

            TextField("Email address", text: $email)
                .textContentType(.emailAddress)
                .townlyField(symbol: "envelope")

            TextField("Full name", text: $name)
                .textContentType(.name)
                .townlyField(symbol: "person.fill")

            TextField("Phone number (optional)", text: $phoneNumber)
                .textContentType(.telephoneNumber)
                .townlyField(symbol: "phone")

            Toggle(isOn: $hasAgreedToConsent) {
                Text("I agree to Townly’s privacy notice and report updates.")
                    .font(.footnote)
                    .foregroundStyle(Color.townlyMutedText)
            }
            .toggleStyle(.checkbox)
            .tint(Color.townlyBlue)

            Button {
                Task {
                    await submitSignUp()
                }
            } label: {
                Label(
                    isSubmitting ? "Saving…" : "Continue with email",
                    systemImage: isSubmitting ? "hourglass" : "arrow.right"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(TownlyPrimaryButtonStyle())
            .disabled(
                isSubmitting ||
                email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                !hasAgreedToConsent
            )

            Text("Your details are saved before you continue to reporting.")
                .font(.caption)
                .foregroundStyle(Color.townlyMutedText)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(
            Color.townlyCard,
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 18, y: 10)
    }

    private func submitSignUp() async {
        isSubmitting = true
        defer { isSubmitting = false }

        do {
            let client = try SupabaseConfiguration.makeClient()

            do {
                _ = try await client.auth.session
            } catch {
                _ = try await client.auth.signInAnonymously()
            }

            let session = try await client.auth.session
            let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

            let user = UserRecord(
                user_id: session.user.id,
                email: trimmedEmail,
                phone: phoneNumber.numericPhone.map { String(describing: $0) },
                active: true,
                name: trimmedName
            )

            try await client
                .from("User")
                .upsert(user, onConflict: "user_id")
                .execute()

            continueToReports()
        } catch {
            errorMessage = error.localizedDescription
            showsError = true
        }
    }
}

private struct UserRecord: Encodable {
    let user_id: UUID
    let email: String
    let phone: String?
    let active: Bool
    let name: String?
}

private extension String {
    var numericPhone: Decimal? {
        let digits = filter(\.isWholeNumber)
        return Decimal(string: digits, locale: Locale(identifier: "en_US_POSIX"))
    }
}

private extension View {
    func townlyField(symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(Color.townlyBlue)
                .frame(width: 18)

            self
        }
        .padding(16)
        .background(Color.townlyBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    WelcomeView {}
}
