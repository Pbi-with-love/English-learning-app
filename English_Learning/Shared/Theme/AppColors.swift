import SwiftUI

/// Design-system color tokens for NordicLingo, exposing fixed brand colors and adaptive light/dark semantic roles.
enum AppColors {

    // MARK: - Brand Colors

    static let nordicBlue = srgb(0x1F, 0x4E, 0x8C)
    static let nordicSky = srgb(0x2B, 0x6C, 0xB0)
    static let iceBlue = srgb(0xEB, 0xF3, 0xFF)
    static let nordicTeal = srgb(0x1B, 0x7A, 0x78)
    static let tealTint = srgb(0xE3, 0xF6, 0xF5)
    static let warmYellow = srgb(0xF2, 0xC1, 0x4E)
    static let warmAmber = srgb(0xD9, 0x77, 0x06)
    static let successGreen = srgb(0x3B, 0xA5, 0x5C)
    static let errorRed = srgb(0xD9, 0x53, 0x4F)

    // MARK: - Adaptive Semantic Roles

    static let primary = Color("NordicPrimary")
    static let onPrimary = Color("NordicOnPrimary")
    static let primaryContainer = Color("NordicPrimaryContainer")
    static let onPrimaryContainer = Color("NordicOnPrimaryContainer")

    static let secondary = Color("NordicSecondary")
    static let onSecondary = Color("NordicOnSecondary")
    static let secondaryContainer = Color("NordicSecondaryContainer")
    static let onSecondaryContainer = Color("NordicOnSecondaryContainer")

    static let tertiary = Color("NordicTertiary")
    static let onTertiary = Color("NordicOnTertiary")
    static let tertiaryContainer = Color("NordicTertiaryContainer")
    static let onTertiaryContainer = Color("NordicOnTertiaryContainer")

    static let error = Color("NordicError")
    static let onError = Color("NordicOnError")
    static let errorContainer = Color("NordicErrorContainer")
    static let onErrorContainer = Color("NordicOnErrorContainer")

    static let success = Color("NordicSuccess")
    static let onSuccess = Color("NordicOnSuccess")
    static let successContainer = Color("NordicSuccessContainer")
    static let onSuccessContainer = Color("NordicOnSuccessContainer")

    static let surface = Color("NordicSurface")
    static let surfaceDim = Color("NordicSurfaceDim")
    static let surfaceBright = Color("NordicSurfaceBright")
    static let surfaceContainerLowest = Color("NordicSurfaceContainerLowest")
    static let surfaceContainerLow = Color("NordicSurfaceContainerLow")
    static let surfaceContainer = Color("NordicSurfaceContainer")
    static let surfaceContainerHigh = Color("NordicSurfaceContainerHigh")
    static let surfaceContainerHighest = Color("NordicSurfaceContainerHighest")

    static let onSurface = Color("NordicOnSurface")
    static let onSurfaceVariant = Color("NordicOnSurfaceVariant")
    static let outline = Color("NordicOutline")
    static let outlineVariant = Color("NordicOutlineVariant")

    private static func srgb(_ red: UInt8, _ green: UInt8, _ blue: UInt8) -> Color {
        Color(
            .sRGB,
            red: Double(red) / 255.0,
            green: Double(green) / 255.0,
            blue: Double(blue) / 255.0,
            opacity: 1.0
        )
    }
}
