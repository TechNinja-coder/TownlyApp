import SwiftUI

struct WelcomeView: View {
    @State private var email = ""
    @State private var phoneNumber = ""
    @State private var hasAgreedToConsent = false

    let continueToReports: () -> Void

    var body: some View {
        ZStack {
            Color.townlyNavy.ignoresSafeArea()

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
    }

    private var brandHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "building.2.crop.circle.fill")
                .font(.system(size: 54, weight: .medium))
                .foregroundStyle(Color.townlyMint)

            Text("Townly")
                .font(.system(size: 42, weight: .bold, design: .rounded))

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
                .townlyField(symbol: "envelope")

            TextField("Phone number (optional)", text: $phoneNumber)
                .townlyField(symbol: "phone")

            Toggle(isOn: $hasAgreedToConsent) {
                Text("I agree to Townly’s privacy notice and report updates.")
                    .font(.footnote)
                    .foregroundStyle(Color.townlyMutedText)
            }
            .toggleStyle(.checkbox)
            .tint(Color.townlyBlue)

            Button(action: continueToReports) {
                Label("Continue with email", systemImage: "arrow.right")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(TownlyPrimaryButtonStyle())

            Text("For now, this takes you straight to reporting—no sign-in or verification required.")
                .font(.caption)
                .foregroundStyle(Color.townlyMutedText)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(.white, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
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
