import SwiftUI

/// Design-system typography tokens using SF Pro and tabular monospaced digits.
enum AppTypography {
    static let displayLg: Font = .system(size: 34, weight: .bold, design: .default)
    static let displayLgMobile: Font = .system(size: 28, weight: .bold, design: .default)
    static let headlineLg: Font = .system(size: 24, weight: .bold, design: .default)
    static let headlineMd: Font = .system(size: 20, weight: .semibold, design: .default)
    static let titleMd: Font = .system(size: 17, weight: .semibold, design: .default)
    static let targetLg: Font = .system(size: 19, weight: .semibold, design: .default)
    static let bodyLg: Font = .system(size: 17, weight: .regular, design: .default)
    static let bodyMd: Font = .system(size: 15, weight: .regular, design: .default)
    static let bodySm: Font = .system(size: 13, weight: .regular, design: .default)
    static let labelLg: Font = .system(size: 16, weight: .semibold, design: .default)
    static let labelMd: Font = .system(size: 13, weight: .semibold, design: .default)
    static let labelSm: Font = .system(size: 11, weight: .semibold, design: .default)
    static let monoSm: Font = .system(size: 12, weight: .semibold, design: .monospaced).monospacedDigit()
}
