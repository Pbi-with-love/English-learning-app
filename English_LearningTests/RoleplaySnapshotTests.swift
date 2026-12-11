import AppKit
import SwiftUI
import UniformTypeIdentifiers
import XCTest
@testable import English_Learning

final class RoleplaySnapshotTests: XCTestCase {

    private let phoneSize = CGSize(width: 393, height: 852)

    @MainActor
    func testRoleplaySnapshotsLightAndDark() throws {
        for (scheme, suffix) in [(ColorScheme.light, "light"), (ColorScheme.dark, "dark")] {
            // 1. Path map
            try attachSnapshot(
                pathMapView(selectedNodeId: nil),
                named: "path-map-\(suffix)",
                colorScheme: scheme
            )

            // 2. Popover open
            try attachSnapshot(
                pathMapView(selectedNodeId: "u1-l4"),
                named: "popover-open-\(suffix)",
                colorScheme: scheme
            )

            // 3. Exercise: choose_reply
            let chooseModel = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
            chooseModel.selectOption(0)
            try attachSnapshot(
                LessonPlayerView(model: chooseModel),
                named: "exercise-choose-reply-\(suffix)",
                colorScheme: scheme
            )

            // 4. Feedback wrong
            let wrongModel = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
            wrongModel.selectOption(1)
            wrongModel.checkAnswer()
            try attachSnapshot(
                LessonPlayerView(model: wrongModel),
                named: "feedback-wrong-\(suffix)",
                colorScheme: scheme
            )

            // 5. Exercise: fill_blank
            let fillModel = modelAtTurn(1)
            fillModel.selectOption(0)
            try attachSnapshot(
                LessonPlayerView(model: fillModel),
                named: "exercise-fill-blank-\(suffix)",
                colorScheme: scheme
            )

            // 6. Feedback correct
            let correctModel = modelAtTurn(1)
            correctModel.selectOption(0)
            correctModel.checkAnswer()
            try attachSnapshot(
                LessonPlayerView(model: correctModel),
                named: "feedback-correct-\(suffix)",
                colorScheme: scheme
            )

            // 7. Exercise: word_bank
            let bankModel = modelAtTurn(2)
            bankModel.addWordToBank("Haluaisin")
            bankModel.addWordToBank("myös")
            try attachSnapshot(
                LessonPlayerView(model: bankModel),
                named: "exercise-word-bank-\(suffix)",
                colorScheme: scheme
            )

            // 8. Exercise: listen_choose
            let listenModel = modelAtTurn(3)
            try attachSnapshot(
                LessonPlayerView(model: listenModel),
                named: "exercise-listen-choose-\(suffix)",
                colorScheme: scheme
            )

            // 9. Exercise: match_pairs
            let matchModel = modelAtTurn(4)
            if let pairs = matchModel.currentUserTurn?.pairs, pairs.count >= 2 {
                matchModel.selectMatchLeft(pairs[0].id)
                _ = matchModel.selectMatchRight(pairs[0].id)
                matchModel.selectMatchLeft(pairs[1].id)
            }
            try attachSnapshot(
                LessonPlayerView(model: matchModel),
                named: "exercise-match-pairs-\(suffix)",
                colorScheme: scheme
            )

            // 10. Lesson complete
            let completeModel = completedModel()
            try attachSnapshot(
                LessonCompleteView(model: completeModel, onComplete: {}),
                named: "lesson-complete-\(suffix)",
                colorScheme: scheme
            )
        }
    }

    // MARK: - Helpers

    @MainActor
    private func pathMapView(selectedNodeId: String?) -> some View {
        VStack(spacing: 0) {
            LearnRootView(initialSelectedNodeId: selectedNodeId)
            BottomTabBar(selection: .constant(.learn))
        }
        .environment(AppSettings())
    }

    @MainActor
    private func modelAtTurn(_ targetIndex: Int) -> LessonPlayerModel {
        let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        while model.currentUserTurnIndex < targetIndex {
            switch model.currentUserTurn?.type {
            case .chooseReply, .fillBlank, .listenChoose:
                model.selectOption(model.currentUserTurn?.answer ?? 0)
            case .wordBank:
                for word in model.currentUserTurn?.answerWords ?? [] {
                    model.addWordToBank(word)
                }
            case .matchPairs:
                for pair in model.currentUserTurn?.pairs ?? [] {
                    model.selectMatchLeft(pair.id)
                    _ = model.selectMatchRight(pair.id)
                }
            case nil:
                return model
            }
            model.checkAnswer()
            model.continueAfterFeedback()
        }
        return model
    }

    @MainActor
    private func completedModel() -> LessonPlayerModel {
        let model = LessonPlayerModel(lesson: RoleplayMock.buyingCoffeeLesson)
        model.selectOption(1)
        model.checkAnswer()
        model.continueAfterFeedback()

        while !model.isComplete {
            switch model.currentUserTurn?.type {
            case .chooseReply, .fillBlank, .listenChoose:
                model.selectOption(model.currentUserTurn?.answer ?? 0)
            case .wordBank:
                for word in model.currentUserTurn?.answerWords ?? [] {
                    model.addWordToBank(word)
                }
            case .matchPairs:
                for pair in model.currentUserTurn?.pairs ?? [] {
                    model.selectMatchLeft(pair.id)
                    _ = model.selectMatchRight(pair.id)
                }
            case nil:
                break
            }
            model.checkAnswer()
            model.continueAfterFeedback()
        }
        return model
    }

    @MainActor
    private func attachSnapshot<V: View>(
        _ view: V,
        named name: String,
        colorScheme: ColorScheme
    ) throws {
        let framed = view
            .frame(width: phoneSize.width, height: phoneSize.height)
            .environment(\.colorScheme, colorScheme)

        let hostingView = NSHostingView(rootView: framed)
        hostingView.frame = CGRect(origin: .zero, size: phoneSize)
        hostingView.appearance = NSAppearance(named: colorScheme == .dark ? .darkAqua : .aqua)

        // Host in an offscreen window so ScrollView and PreferenceKeys lay out and draw cleanly.
        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: phoneSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = hostingView.appearance
        window.contentView = hostingView
        window.layoutIfNeeded()
        hostingView.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        hostingView.layoutSubtreeIfNeeded()

        guard let rep = hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds) else {
            XCTFail("Failed to allocate bitmap representation for \(name)")
            return
        }
        hostingView.cacheDisplay(in: hostingView.bounds, to: rep)

        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            XCTFail("Failed to encode PNG for \(name)")
            return
        }

        let attachment = XCTAttachment(data: pngData, uniformTypeIdentifier: UTType.png.identifier)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
