import Foundation
import Testing
@testable import CraCore

struct CraChineseLocalizationTests {
    @Test func stableIdentifiersNeverTranslate() {
        #expect(SettingsTab.profiles.rawValue == "profiles")
        #expect(SiteMoreMenu.Row.clearCache.rawValue == "Clear Cache")
        #expect(Boost.TextCase.upper.rawValue == "upper")
    }

    @Test func permissionMeaningAndOriginRemainIntact() {
        let message = PermissionPrompt.message(origin: "https://example.test", kinds: 3)
        #expect(message.contains("https://example.test"))
        if CraL10n.isChinese {
            #expect(message.contains("摄像头"))
            #expect(message.contains("麦克风"))
            #expect(!message.contains("camera"))
        } else {
            #expect(message == "https://example.test wants to use your camera and microphone")
        }
    }

    @Test func translatedMenuAndEnglishFallback() {
        #expect(SettingsTab.general.title == (CraL10n.isChinese ? "通用" : "General"))
        #expect(SiteMoreMenu.Row.clearCache.title == (CraL10n.isChinese ? "清空缓存" : "Clear Cache"))
        #expect(CraL10n.text("unknown developer string") == "unknown developer string")
    }

    @Test func settingsCanSearchChineseAndEnglish() {
        #expect(!SettingsSearch.results(for: "sidebar").isEmpty)
        if CraL10n.isChinese {
            let results = SettingsSearch.results(for: "标签页")
            #expect(!results.isEmpty)
            #expect(results.contains { $0.title.contains("标签页") })
            #expect(!SettingsSearch.results(for: "界面语言").isEmpty)
            #expect(!SettingsSearch.results(for: "个人资料").isEmpty)
        }
        // Preserve upstream's English word-prefix semantics.
        let entry = SettingsEntry(tab: .general, section: "", title: "Dark Mode", detail: "", marked: true)
        #expect(SettingsSearch.results(for: "ark", in: [entry]).isEmpty)
    }
}
