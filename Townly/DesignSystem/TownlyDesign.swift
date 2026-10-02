import SwiftUI

extension Color {
    static let townlyNavy = Color(red: 0.06, green: 0.13, blue: 0.22)
    static let townlyBlue = Color(red: 0.08, green: 0.37, blue: 0.82)
    static let townlyMint = Color(red: 0.45, green: 0.91, blue: 0.73)
    static let townlyBackground = Color(red: 0.95, green: 0.97, blue: 0.99)
    static let townlyMutedText = Color(red: 0.34, green: 0.39, blue: 0.47)
}

struct TownlyPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .background(
                Color.townlyBlue.opacity(configuration.isPressed ? 0.78 : 1),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
    }
}
