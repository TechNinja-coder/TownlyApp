import SwiftUI

extension Color {
    static let townlyNavy = Color(red: 0.06, green: 0.13, blue: 0.22)
    static let townlyBlue = Color(red: 0.08, green: 0.37, blue: 0.82)
    static let townlyMint = Color(red: 0.45, green: 0.91, blue: 0.73)
    static let townlyBackground = Color(red: 0.96, green: 0.98, blue: 1.00)
    static let townlyMutedText = Color(red: 0.34, green: 0.39, blue: 0.47)
    static let townlyCard = Color.white
    static let townlyTeal = Color(red: 0.08, green: 0.70, blue: 0.72)
    static let townlySky = Color(red: 0.86, green: 0.95, blue: 1.00)
    static let townlyGreen = Color(red: 0.18, green: 0.76, blue: 0.58)
    static let townlyWarm = Color(red: 1.0, green: 0.76, blue: 0.56)
}

struct TownlyPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [Color.townlyBlue, Color.townlyTeal],
                        startPoint: .leading,
                        endPoint: .trailing
                    )

                    if configuration.isPressed {
                        Color.black.opacity(0.08)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.townlyBlue.opacity(0.24), radius: 12, y: 8)
    }
}
