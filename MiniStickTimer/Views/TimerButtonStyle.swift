import SwiftUI

struct TimerButtonStyle: ButtonStyle {
    @Environment(\.isFocused) var isFocused

    private let orangeTop = Color(red: 1.00, green: 0.50, blue: 0.28)
    private let orangeBottom = Color(red: 0.92, green: 0.28, blue: 0.20)
    private let blueEdge = Color(red: 0.32, green: 0.52, blue: 0.72)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 34, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
            .tracking(1.5)
            .padding(.horizontal, 56)
            .padding(.vertical, 22)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isFocused
                                ? [Color.white, orangeTop]
                                : [orangeTop, orangeBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(blueEdge, lineWidth: 4)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : (isFocused ? 1.08 : 1.0))
            .shadow(color: .black.opacity(0.5), radius: isFocused ? 20 : 10, y: 8)
            .animation(.easeInOut(duration: 0.15), value: isFocused)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}
