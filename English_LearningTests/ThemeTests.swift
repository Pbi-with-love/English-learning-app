import Testing
@testable import English_Learning

struct ThemeTests {

    @Test func spacingMatchesDesignSystem() {
        #expect(AppSpacing.xs == 4)
        #expect(AppSpacing.sm == 8)
        #expect(AppSpacing.md == 12)
        #expect(AppSpacing.lg == 16)
        #expect(AppSpacing.xl == 24)
        #expect(AppSpacing.xxl == 32)
        #expect(AppSpacing.section == 40)
    }

    @Test func radiusMatchesDesignSystem() {
        #expect(AppRadius.sm == 8)
        #expect(AppRadius.defaultRadius == 12)
        #expect(AppRadius.md == 14)
        #expect(AppRadius.lg == 16)
        #expect(AppRadius.xl == 20)
        #expect(AppRadius.full == 9999)
    }

    @Test func motionRespectsReduceMotion() {
        #expect(AppMotion.tapFeedback(reduceMotion: true) == nil)
        #expect(AppMotion.sheetEnter(reduceMotion: true) == nil)
        #expect(AppMotion.nodePulse(reduceMotion: true) == nil)

        #expect(AppMotion.tapFeedback(reduceMotion: false) != nil)
        #expect(AppMotion.sheetEnter(reduceMotion: false) != nil)
        #expect(AppMotion.nodePulse(reduceMotion: false) != nil)
    }

    @Test func languagePairTargetLabel() {
        let enToFi = LanguagePair(source: .en, target: .fi)
        #expect(enToFi.targetLabel == "Finnish")
        #expect(enToFi.sourceLabel == "English")
        #expect(enToFi.frontFieldLabel == "Front (Finnish)")
        #expect(enToFi.backFieldLabel == "Back (English)")

        let fiToEn = LanguagePair(source: .fi, target: .en)
        #expect(fiToEn.targetLabel == "English")
        #expect(fiToEn.sourceLabel == "Finnish")
        #expect(fiToEn.frontFieldLabel == "Front (English)")
        #expect(fiToEn.backFieldLabel == "Back (Finnish)")
    }
}
