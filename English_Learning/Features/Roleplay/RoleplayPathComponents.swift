import SwiftUI

/// Collects each lesson node circle's center anchor for drawing the winding trail behind nodes.
struct NodeCenterPreferenceKey: PreferenceKey {
    static let defaultValue: [String: Anchor<CGPoint>] = [:]

    static func reduce(
        value: inout [String: Anchor<CGPoint>],
        nextValue: () -> [String: Anchor<CGPoint>]
    ) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

/// Sticky top header on the Learn path showing the language direction, streak, and settings action.
struct RoleplayPathHeader: View {
    let pair: LanguagePair
    let streakDays: Int
    let openSettings: () -> Void

    private enum Metrics {
        static let hairlineHeight: CGFloat = 1
        static let pillMinHeight: CGFloat = 32
    }

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            pairBadge
            streakPill

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("learn.settings")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
        .background(AppColors.surfaceContainerLow.opacity(0.95))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppColors.outlineVariant.opacity(0.6))
                .frame(height: Metrics.hairlineHeight)
        }
    }

    private var pairBadge: some View {
        Text("\(pair.source.code) → \(pair.target.code)")
            .font(AppTypography.labelMd)
            .foregroundStyle(AppColors.primary)
            .lineLimit(1)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .frame(minHeight: Metrics.pillMinHeight)
            .background(
                Capsule()
                    .fill(AppColors.surfaceContainerLowest)
                    .cardShadow()
            )
            .overlay(
                Capsule()
                    .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: 1)
            )
            .accessibilityLabel("\(pair.sourceLabel) to \(pair.targetLabel)")
            .accessibilityIdentifier("learn.pairBadge")
    }

    private var streakPill: some View {
        HStack(spacing: AppSpacing.xs) {
            Image(systemName: "flame.fill")
                .font(AppTypography.labelMd)
                .foregroundStyle(AppColors.secondary)
                .accessibilityHidden(true)

            Text("\(streakDays)")
                .font(AppTypography.monoSm)
                .monospacedDigit()
                .foregroundStyle(AppColors.onSecondaryContainer)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.xs)
        .frame(minHeight: Metrics.pillMinHeight)
        .background(
            Capsule()
                .fill(AppColors.secondaryContainer)
        )
        .overlay(
            Capsule()
                .stroke(AppColors.warmYellow.opacity(0.45), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(streakDays) day streak")
        .accessibilityIdentifier("learn.streak")
    }
}

/// Banner card introducing a roleplay unit with active progress or locked unlock hint.
struct UnitBannerCard: View {
    let unit: PathUnit
    let unitNumber: Int

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Metrics {
        static let progressWidth: CGFloat = 80
        static let progressHeight: CGFloat = 8
        static let outerArcSize: CGFloat = 112
        static let innerArcSize: CGFloat = 60
        static let outerArcWidth: CGFloat = 14
        static let innerArcWidth: CGFloat = 10
    }

    var body: some View {
        Group {
            if unit.isLocked {
                lockedCard
            } else {
                activeCard
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("learn.unit.\(unitNumber)")
    }

    private var activeCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(alignment: .center, spacing: AppSpacing.sm) {
                Text(unit.title)
                    .font(AppTypography.titleMd)
                    .foregroundStyle(activeTitleColor)

                Spacer(minLength: AppSpacing.sm)

                Chip(text: unit.level.code, style: .level)
                    .overlay(
                        Capsule()
                            .stroke(AppColors.iceBlue.opacity(0.28), lineWidth: 1)
                    )
            }

            HStack(alignment: .center, spacing: AppSpacing.md) {
                Text("\(unit.completedCount) of \(unit.lessons.count) dialogues completed")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.iceBlue)

                Spacer(minLength: AppSpacing.sm)

                progressBar
            }
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(
                        LinearGradient(
                            colors: [AppColors.nordicBlue, AppColors.nordicSky],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                decorativeContour
            }
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.lg))
            .cardShadow()
        )
    }

    private var lockedCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(alignment: .center, spacing: AppSpacing.sm) {
                Text(unit.title)
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Spacer(minLength: AppSpacing.sm)

                Chip(text: unit.level.code, style: .level)
            }

            Text(unit.unlockHint ?? "Complete the previous unit to unlock")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(
                    LinearGradient(
                        colors: [AppColors.surfaceContainerLowest, AppColors.surfaceContainerLow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cardShadow()
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.outlineVariant.opacity(0.8), lineWidth: 1)
        )
    }

    private var activeTitleColor: Color {
        colorScheme == .dark ? AppColors.iceBlue : AppColors.onPrimary
    }

    private var progressFraction: CGFloat {
        guard !unit.lessons.isEmpty else { return 0 }
        return CGFloat(unit.completedCount) / CGFloat(unit.lessons.count)
    }

    private var progressBar: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(AppColors.iceBlue.opacity(0.22))
                .frame(width: Metrics.progressWidth, height: Metrics.progressHeight)

            Capsule()
                .fill(AppColors.warmYellow)
                .frame(
                    width: Metrics.progressWidth * progressFraction,
                    height: Metrics.progressHeight
                )
                .animation(AppMotion.tapFeedback(reduceMotion: reduceMotion), value: unit.completedCount)
        }
        .accessibilityHidden(true)
    }

    private var decorativeContour: some View {
        ZStack {
            Circle()
                .stroke(AppColors.iceBlue.opacity(0.10), lineWidth: Metrics.outerArcWidth)
                .frame(width: Metrics.outerArcSize, height: Metrics.outerArcSize)

            Circle()
                .stroke(AppColors.iceBlue.opacity(0.10), lineWidth: Metrics.innerArcWidth)
                .frame(width: Metrics.innerArcSize, height: Metrics.innerArcSize)
        }
        .offset(x: AppSpacing.xl, y: AppSpacing.xl)
        .accessibilityHidden(true)
    }
}

/// Complete unit section containing its banner card and winding zig-zag path of lesson nodes.
struct UnitPathSection: View {
    let unit: PathUnit
    let unitNumber: Int
    let selectedNodeId: String?
    let onSelectNode: (String) -> Void
    let onDismissPopover: () -> Void
    let onStartLesson: (String) -> Void

    private static let zigZagOffsets: [CGFloat] = [0, -44, 44, -28, 36]

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            UnitBannerCard(unit: unit, unitNumber: unitNumber)

            VStack(spacing: AppSpacing.md) {
                ForEach(Array(unit.lessons.enumerated()), id: \.element.id) { index, node in
                    VStack(spacing: AppSpacing.md) {
                        LessonNodeButton(
                            node: node,
                            horizontalOffset: horizontalOffset(for: index),
                            isExpanded: selectedNodeId == node.id,
                            onTap: { onSelectNode(node.id) }
                        )

                        if selectedNodeId == node.id {
                            LessonPopoverCard(
                                node: node,
                                onDismiss: onDismissPopover,
                                onStart: { onStartLesson(node.id) }
                            )
                            .id("popover.\(node.id)")
                            .transition(.opacity.combined(with: .scale(scale: 0.96, anchor: .top)))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.xs)
            .backgroundPreferenceValue(NodeCenterPreferenceKey.self) { anchors in
                GeometryReader { proxy in
                    PathTrailLayer(
                        lessons: unit.lessons,
                        anchors: anchors,
                        proxy: proxy,
                        isUnitLocked: unit.isLocked
                    )
                }
            }
        }
    }

    private func horizontalOffset(for index: Int) -> CGFloat {
        Self.zigZagOffsets[index % Self.zigZagOffsets.count]
    }
}

/// Draws subtle Nordic contour accents and smooth cubic Bezier trails between consecutive nodes.
private struct PathTrailLayer: View {
    let lessons: [PathLessonNode]
    let anchors: [String: Anchor<CGPoint>]
    let proxy: GeometryProxy
    let isUnitLocked: Bool

    @Environment(\.colorScheme) private var colorScheme

    private enum Metrics {
        static let glowWidth: CGFloat = 14
        static let completedWidth: CGFloat = 5
        static let dashedWidth: CGFloat = 4
        static let dashLength: CGFloat = 8
    }

    var body: some View {
        ZStack {
            nordicContourAccents

            ForEach(0..<max(lessons.count - 1, 0), id: \.self) { index in
                segmentView(from: lessons[index], to: lessons[index + 1])
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func segmentView(from startNode: PathLessonNode, to endNode: PathLessonNode) -> some View {
        if let startAnchor = anchors[startNode.id], let endAnchor = anchors[endNode.id] {
            let start = proxy[startAnchor]
            let end = proxy[endAnchor]
            let path = connectorPath(from: start, to: end)
            let isCompletedSegment = !isUnitLocked
                && startNode.state == .completed
                && endNode.state != .locked

            if isCompletedSegment {
                path
                    .stroke(
                        AppColors.primaryContainer.opacity(colorScheme == .dark ? 0.35 : 0.7),
                        style: StrokeStyle(lineWidth: Metrics.glowWidth, lineCap: .round)
                    )

                path
                    .stroke(
                        colorScheme == .dark ? AppColors.primary : AppColors.nordicSky,
                        style: StrokeStyle(lineWidth: Metrics.completedWidth, lineCap: .round)
                    )
            } else {
                path
                    .stroke(
                        AppColors.outlineVariant,
                        style: StrokeStyle(
                            lineWidth: Metrics.dashedWidth,
                            lineCap: .round,
                            dash: [Metrics.dashLength, Metrics.dashLength]
                        )
                    )
            }
        }
    }

    private func connectorPath(from start: CGPoint, to end: CGPoint) -> Path {
        let midY = (start.y + end.y) / 2
        var path = Path()
        path.move(to: start)
        path.addCurve(
            to: end,
            control1: CGPoint(x: start.x, y: midY),
            control2: CGPoint(x: end.x, y: midY)
        )
        return path
    }

    private var nordicContourAccents: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height

            Ellipse()
                .fill(AppColors.surfaceContainer.opacity(0.6))
                .frame(width: 88, height: 52)
                .position(x: width * 0.14, y: min(120, height * 0.22))

            Ellipse()
                .fill(AppColors.surfaceContainer.opacity(0.55))
                .frame(width: 96, height: 60)
                .position(x: width * 0.86, y: min(260, height * 0.55))
        }
    }
}

/// Circular lesson node along the path with state-specific styling, Start pill, and pulsing ring.
struct LessonNodeButton: View {
    let node: PathLessonNode
    let horizontalOffset: CGFloat
    let isExpanded: Bool
    let onTap: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    private enum Metrics {
        static let standardSize: CGFloat = 64
        static let currentSize: CGFloat = 76
        static let borderWidth: CGFloat = 4
        static let pulseRingWidth: CGFloat = 4
        static let pulseMaxScale: CGFloat = 1.18
        static let startPillBorderWidth: CGFloat = 1.5
    }

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            if node.state == .current {
                startPill
                    .padding(.bottom, AppSpacing.xs)
            }

            Button(action: onTap) {
                VStack(spacing: AppSpacing.xs) {
                    nodeCircle
                        .anchorPreference(key: NodeCenterPreferenceKey.self, value: .center) {
                            [node.id: $0]
                        }

                    labelPill
                }
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityLabel(accessibilityLabelText)
            .accessibilityValue(isExpanded ? "Selected" : "")
            .accessibilityIdentifier("learn.node.\(node.id)")
        }
        .offset(x: horizontalOffset)
        .onAppear {
            guard node.state == .current, !reduceMotion else { return }
            isPulsing = true
        }
        .onChange(of: reduceMotion) { _, newValue in
            isPulsing = (node.state == .current && !newValue)
        }
    }

    private var nodeSize: CGFloat {
        node.state == .current ? Metrics.currentSize : Metrics.standardSize
    }

    private var startPill: some View {
        Text("Start")
            .font(AppTypography.labelMd)
            .foregroundStyle(colorScheme == .dark ? AppColors.onSecondary : AppColors.onSecondaryContainer)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(AppColors.warmYellow)
                    .cardShadow()
            )
            .overlay(
                Capsule()
                    .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.startPillBorderWidth)
            )
            .accessibilityHidden(true)
    }

    private var nodeCircle: some View {
        ZStack {
            if node.state == .current {
                Circle()
                    .stroke(pulseRingColor, lineWidth: Metrics.pulseRingWidth)
                    .frame(width: nodeSize, height: nodeSize)
                    .scaleEffect(isPulsing && !reduceMotion ? Metrics.pulseMaxScale : 1.0)
                    .opacity(reduceMotion ? 0.35 : (isPulsing ? 0.14 : 0.48))
                    .animation(AppMotion.nodePulse(reduceMotion: reduceMotion), value: isPulsing)
                    .accessibilityHidden(true)
            }

            Circle()
                .fill(circleFill)
                .frame(width: nodeSize, height: nodeSize)
                .overlay(
                    Circle()
                        .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.borderWidth)
                )
                .cardShadow()

            Image(systemName: iconSymbolName)
                .font(node.state == .current ? AppTypography.displayLgMobile : AppTypography.headlineLg)
                .foregroundStyle(iconColor)
                .accessibilityHidden(true)
        }
    }

    private var labelPill: some View {
        Text(node.shortLabel)
            .font(AppTypography.labelMd)
            .foregroundStyle(node.state == .current ? AppColors.primary : AppColors.onSurfaceVariant)
            .lineLimit(1)
            .padding(.horizontal, node.state == .current ? AppSpacing.md : AppSpacing.sm)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(AppColors.surfaceContainerLowest.opacity(node.state == .locked ? 0.85 : 0.95))
                    .cardShadow()
            )
            .overlay(
                Capsule()
                    .stroke(
                        AppColors.outlineVariant.opacity(node.state == .current ? 0.5 : 0),
                        lineWidth: 1
                    )
            )
    }

    private var circleFill: AnyShapeStyle {
        switch node.state {
        case .completed, .current:
            if colorScheme == .dark {
                AnyShapeStyle(AppColors.primary)
            } else {
                AnyShapeStyle(
                    LinearGradient(
                        colors: [AppColors.nordicSky, AppColors.primary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            }
        case .locked:
            AnyShapeStyle(AppColors.surfaceContainerHigh)
        }
    }

    private var pulseRingColor: Color {
        colorScheme == .dark ? AppColors.primary : AppColors.nordicSky
    }

    private var iconSymbolName: String {
        switch node.state {
        case .completed:
            "checkmark"
        case .current:
            node.iconName
        case .locked:
            "lock.fill"
        }
    }

    private var iconColor: Color {
        switch node.state {
        case .completed, .current:
            AppColors.onPrimary
        case .locked:
            AppColors.onSurfaceVariant
        }
    }

    private var accessibilityLabelText: String {
        switch node.state {
        case .completed:
            "\(node.title), completed"
        case .current:
            "\(node.title), current lesson"
        case .locked:
            "\(node.title), locked"
        }
    }
}

/// Inline action card displayed below a tapped lesson node with goal details and CTA.
struct LessonPopoverCard: View {
    let node: PathLessonNode
    let onDismiss: () -> Void
    let onStart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(node.title)
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.onSurface)

                    Text("\(node.turnCount) turns · \(node.subtitle)")
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }

                Spacer(minLength: AppSpacing.sm)

                IconButton(
                    systemImage: "xmark",
                    accessibilityLabel: "Close lesson details",
                    action: onDismiss
                )
                .accessibilityIdentifier("learn.popover.close")
            }

            Text(node.goal)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
                .fixedSize(horizontal: false, vertical: true)

            if node.state == .locked {
                lockedFooter
            } else {
                PrimaryButton(
                    title: node.state == .completed ? "Practice again" : "Start lesson",
                    action: onStart
                )
                .accessibilityIdentifier("learn.popover.start")
            }
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surfaceContainerLowest)
                .cardShadow()
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.outlineVariant.opacity(0.8), lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("learn.popover")
    }

    private var lockedFooter: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: "lock.fill")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .accessibilityHidden(true)

                Text("Complete the previous lesson to unlock")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .accessibilityIdentifier("learn.popover.lockedMessage")
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.sm)
                    .fill(AppColors.surfaceContainerLow)
            )

            PrimaryButton(title: "Locked", systemImage: "lock.fill") {}
                .disabled(true)
        }
    }
}
