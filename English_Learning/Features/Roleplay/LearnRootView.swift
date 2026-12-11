import SwiftUI

/// Roleplay path map root view for the Learn tab.
struct LearnRootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.openSettings) private var openSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var pathModel: RoleplayPathModel

    init(initialSelectedNodeId: String? = nil) {
        let model = RoleplayPathModel()
        if let initialSelectedNodeId {
            model.selectNode(initialSelectedNodeId)
        }
        _pathModel = State(initialValue: model)
    }

    var body: some View {
        VStack(spacing: 0) {
            RoleplayPathHeader(
                pair: settings.pair,
                streakDays: pathModel.streakDays,
                openSettings: openSettings
            )

            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: AppSpacing.xl) {
                        ForEach(Array(pathModel.units.enumerated()), id: \.element.id) { index, unit in
                            UnitPathSection(
                                unit: unit,
                                unitNumber: index + 1,
                                selectedNodeId: pathModel.selectedNodeId,
                                onSelectNode: { nodeId in
                                    withAnimation(AppMotion.sheetEnter(reduceMotion: reduceMotion)) {
                                        pathModel.selectNode(nodeId)
                                    }
                                },
                                onDismissPopover: {
                                    withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
                                        pathModel.dismissPopover()
                                    }
                                },
                                onStartLesson: { nodeId in
                                    pathModel.startLesson(for: nodeId)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.top, AppSpacing.md)
                    .padding(.bottom, AppSpacing.xxl)
                }
                .onChange(of: pathModel.selectedNodeId) { _, newValue in
                    guard let newValue else { return }
                    let targetId = "popover.\(newValue)"
                    withAnimation(AppMotion.sheetEnter(reduceMotion: reduceMotion)) {
                        scrollProxy.scrollTo(targetId, anchor: .center)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(pathBackground)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.learn")
        .navigationDestination(item: $pathModel.activeLesson) { lesson in
            LessonPlayerView(lesson: lesson) {
                pathModel.completeLesson(id: lesson.id)
            }
        }
    }

    private var pathBackground: some View {
        LinearGradient(
            colors: [AppColors.surfaceContainerLow, AppColors.surface],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

#Preview("Light") {
    NavigationStack {
        LearnRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 787)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        LearnRootView()
    }
    .environment(AppSettings())
    .frame(width: 393, height: 787)
    .preferredColorScheme(.dark)
}

#Preview("Light - Popover") {
    NavigationStack {
        LearnRootView(initialSelectedNodeId: "u1-l4")
    }
    .environment(AppSettings())
    .frame(width: 393, height: 787)
    .preferredColorScheme(.light)
}

#Preview("Dark - Popover") {
    NavigationStack {
        LearnRootView(initialSelectedNodeId: "u1-l4")
    }
    .environment(AppSettings())
    .frame(width: 393, height: 787)
    .preferredColorScheme(.dark)
}
