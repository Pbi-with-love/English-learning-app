import SwiftUI

/// Tactile press-feedback button style respecting the design system's 120ms tap curve and Reduce Motion.
struct TactileButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.98
    var pressedOpacity: Double = 0.88

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? pressedScale : 1)
            .opacity(configuration.isPressed ? pressedOpacity : 1)
            .animation(AppMotion.tapFeedback(reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}
