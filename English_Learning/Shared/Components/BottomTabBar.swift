import SwiftUI

/// Primary top-level destinations in the NordicLingo mobile shell.
enum AppTab: String, CaseIterable, Identifiable, Sendable {
    case learn
    case cards
    case read
    case speak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .learn: "Learn"
        case .cards: "Cards"
        case .read: "Read"
        case .speak: "Speak"
        }
    }

    var systemImage: String {
        switch self {
        case .learn: "point.topleft.down.to.point.bottomright.curvepath"
        case .cards: "rectangle.on.rectangle"
        case .read: "book"
        case .speak: "mic"
        }
    }

    var accessibilityIdentifier: String {
        "tab.\(rawValue)"
    }
}

/// Custom bottom tab bar replacing system TabView chrome for mobile layout parity on macOS and iOS.
struct BottomTabBar: View {
    @Binding var selection: AppTab

    private enum Metrics {
        static let minTabHeight: CGFloat = 48
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ForEach(AppTab.allCases) { tab in
                tabButton(for: tab)
            }
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.surfaceContainerLowest)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(AppColors.outlineVariant.opacity(0.6))
                .frame(height: Metrics.borderWidth)
        }
    }

    private func tabButton(for tab: AppTab) -> some View {
        let isSelected = selection == tab

        return Button {
            selection = tab
        } label: {
            VStack(spacing: AppSpacing.xs) {
                Image(systemName: tab.systemImage)
                    .font(AppTypography.titleMd)
                    .symbolVariant(isSelected ? .fill : .none)
                    .accessibilityHidden(true)

                Text(tab.title)
                    .font(AppTypography.labelSm)
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? AppColors.primary : AppColors.onSurfaceVariant)
            .frame(maxWidth: .infinity, minHeight: Metrics.minTabHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier(tab.accessibilityIdentifier)
    }
}

#Preview("Light") {
    @Previewable @State var selection: AppTab = .learn
    VStack {
        Spacer()
        BottomTabBar(selection: $selection)
    }
    .frame(width: 393, height: 180)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    @Previewable @State var selection: AppTab = .cards
    VStack {
        Spacer()
        BottomTabBar(selection: $selection)
    }
    .frame(width: 393, height: 180)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
