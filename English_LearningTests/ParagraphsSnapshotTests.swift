import AppKit
import SwiftUI
import XCTest
@testable import English_Learning

/// Renders all 8 Spec 005 screens in Light and Dark modes at 393x852 using SwiftUI ImageRenderer
/// and attaches the PNGs to the test result bundle for visual verification.
@MainActor
final class ParagraphsSnapshotTests: XCTestCase {

    private let phoneSize = CGSize(width: 393, height: 852)

    func testSnapshotListLightAndDark() throws {
        let store = ParagraphsStore()
        store.selectFilter(.level(.a2))
        let view = ReadRootView(store: store)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-list")
    }

    func testSnapshotListEmptyLightAndDark() throws {
        let store = ParagraphsStore()
        store.selectFilter(.level(.c1))
        let view = ReadRootView(store: store)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-list-empty")
    }

    func testSnapshotReaderLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let view = ParagraphReaderView(model: ReaderModel(paragraph: sauna))
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-reader")
    }

    func testSnapshotReaderWordPanelLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let model = ReaderModel(paragraph: sauna)
        let tokens = ParagraphTokenizer.tokenize(paragraph: sauna.paragraphs[0])
        let saunan = try XCTUnwrap(tokens.first { $0.word == "saunan" })
        model.selectWord(saunan)

        let view = ParagraphReaderView(model: model)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-reader-word-panel")
    }

    func testSnapshotReaderTranslationLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let model = ReaderModel(paragraph: sauna)
        model.toggleTranslation()

        let view = ParagraphReaderView(model: model)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-reader-translation")
    }

    func testSnapshotQuizCorrectLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let model = QuizModel(paragraph: sauna)
        model.selectOption(0) // Q1 correct

        let view = ParagraphQuizView(model: model)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-quiz-correct")
    }

    func testSnapshotQuizWrongLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let model = QuizModel(paragraph: sauna)
        model.selectOption(0)
        model.advance() // Q2 where correctIndex == 1
        model.selectOption(0) // Q2 wrong

        let view = ParagraphQuizView(model: model)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-quiz-wrong")
    }

    func testSnapshotQuizResultLightAndDark() throws {
        let sauna = try XCTUnwrap(ParagraphMockData.paragraphs.first { $0.id == "sauna" })
        let model = QuizModel(paragraph: sauna)
        model.selectOption(0)
        model.advance()
        model.selectOption(1)
        model.advance()
        model.selectOption(0)
        model.advance()

        let view = ParagraphQuizView(model: model)
            .environment(AppSettings())
        try attachBothAppearances(view, baseName: "paragraphs-quiz-result")
    }

    // MARK: - Helpers

    private func attachBothAppearances<V: View>(_ view: V, baseName: String) throws {
        try renderAndAttach(view, colorScheme: .light, name: "\(baseName)-light")
        try renderAndAttach(view, colorScheme: .dark, name: "\(baseName)-dark")
    }

    private func renderAndAttach<V: View>(_ view: V, colorScheme: ColorScheme, name: String) throws {
        let appearance = NSAppearance(named: colorScheme == .dark ? .darkAqua : .aqua)
        let wrapped = view
            .frame(width: phoneSize.width, height: phoneSize.height)
            .environment(\.colorScheme, colorScheme)

        let hostingView = NSHostingView(rootView: wrapped)
        hostingView.frame = CGRect(origin: .zero, size: phoneSize)
        hostingView.appearance = appearance

        // Attach to an offscreen, non-activating window so NSScrollView lays out and renders its content.
        let window = NSWindow(
            contentRect: CGRect(origin: .zero, size: phoneSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = appearance
        window.contentView = hostingView
        hostingView.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        hostingView.layoutSubtreeIfNeeded()

        let bitmap = try XCTUnwrap(
            hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds),
            "Failed to create bitmapImageRep for \(name)"
        )
        hostingView.cacheDisplay(in: hostingView.bounds, to: bitmap)
        let pngData = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]), "Failed to encode PNG for \(name)")

        let attachment = XCTAttachment(data: pngData, uniformTypeIdentifier: "public.png")
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
