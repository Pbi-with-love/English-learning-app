import SwiftUI

/// Design-system ambient shadow for elevated card surfaces.
extension View {
    func cardShadow() -> some View {
        shadow(
            color: Color(red: 26.0 / 255.0, green: 28.0 / 255.0, blue: 32.0 / 255.0).opacity(0.05),
            radius: 5,
            x: 0,
            y: 2
        )
    }
}
