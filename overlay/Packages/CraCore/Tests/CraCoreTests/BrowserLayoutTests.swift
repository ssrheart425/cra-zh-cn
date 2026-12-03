import CraCore
import Foundation
import Testing

struct BrowserLayoutTests {
    @Test func layoutPreferenceStaysOutOfUsageReports() {
        var settings = AppSettings()
        settings.browserLayout = .top
        #expect(UsageStats.changedSettings(settings)["browserLayout"] == nil)
        #expect(UsageStats.unreportedSettings.contains("browserLayout"))
    }

    @Test func layoutOptionCanBeFoundInSettings() {
        let results = SettingsSearch.results(for: CraL10n.isChinese ? "浏览器布局" : "Browser layout")
        #expect(results.contains { $0.tab == .general && $0.title == CraL10n.text("Browser layout") })
    }

    @Test func oldAndUnknownSettingsKeepSidebarLayout() throws {
        for json in ["{}", #"{"browserLayout":"future-layout"}"#] {
            let settings = try JSONDecoder().decode(AppSettings.self, from: Data(json.utf8))
            #expect(settings.browserLayout == .sidebar)
        }
    }

    @Test func topLayoutSurvivesRestartWithoutChangingToolbarPreference() throws {
        var settings = AppSettings()
        settings.browserLayout = .top
        settings.showToolbar = false
        let restored = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(settings))
        #expect(restored.browserLayout == .top)
        #expect(!restored.showToolbar)
    }

    @Test func drawerAndSidebarRememberIndependentChoices() throws {
        var window = WindowSession()
        #expect(window.sidebarIsVisible(layout: .sidebar))
        #expect(!window.sidebarIsVisible(layout: .top))
        window.setSidebarVisible(true, layout: .top)
        window.setSidebarVisible(false, layout: .sidebar)
        let restored = try JSONDecoder().decode(WindowSession.self, from: JSONEncoder().encode(window))
        #expect(restored.sidebarIsVisible(layout: .top))
        #expect(!restored.sidebarIsVisible(layout: .sidebar))
    }

    @Test func oldWindowsHaveNoExtraOpenBookmarks() throws {
        var object = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(WindowSession())) as? [String: Any])
        object.removeValue(forKey: "topSidebarVisible")
        object.removeValue(forKey: "topOpenPinnedTabs")
        let restored = try JSONDecoder().decode(WindowSession.self, from: JSONSerialization.data(withJSONObject: object))
        #expect(!restored.topSidebarVisible)
        #expect(restored.topOpenPinnedTabs.isEmpty)
    }

    @Test func openedBookmarksSurviveRestart() throws {
        var window = WindowSession()
        let id = UUID()
        window.topOpenPinnedTabs.insert(id)
        let restored = try JSONDecoder().decode(WindowSession.self, from: JSONEncoder().encode(window))
        #expect(restored.topOpenPinnedTabs == [id])
    }

    @Test func chromeReservesSpaceOnlyOutsidePageFullscreen() {
        #expect(TopChromeLayout.reservedHeight(layout: .sidebar, pageFullscreen: false) == 0)
        #expect(TopChromeLayout.reservedHeight(layout: .top, pageFullscreen: true) == 0)
        #expect(TopChromeLayout.reservedHeight(layout: .top, pageFullscreen: false) == 114)
        let frame = CGRect(x: 12, y: 8, width: 800, height: 600)
        #expect(TopChromeLayout.contentFrame(frame, reserving: 114) == CGRect(x: 12, y: 8, width: 800, height: 486))
        #expect(TopChromeLayout.contentFrame(frame, reserving: 900).height == 0)
        #expect(TopChromeLayout.contentFrame(frame, reserving: 0) == frame)
    }
}
