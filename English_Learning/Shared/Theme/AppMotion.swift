import SwiftUI

/// Design-system motion curves that disable animation when Reduce Motion is enabled.
enum AppMotion {
    static func tapFeedback(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: 0.12)
    }

    static func sheetEnter(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .timingCurve(0.2, 0, 0, 1, duration: 0.24)
    }

    static func nodePulse(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeInOut(duration: 1.8).repeatForever(autoreverses: true)
    }
}
