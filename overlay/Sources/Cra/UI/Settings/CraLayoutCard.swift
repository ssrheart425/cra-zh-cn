import SwiftUI

struct CraLayoutCard: View {
    @Environment(SidebarStore.self) private var store

    var body: some View {
        @Bindable var store = store
        SettingsCard {
            SettingsCardRow {
                Text(CraL10n.text("Browser layout"))
            } trailing: {
                Picker(CraL10n.text("Browser layout"), selection: $store.settings.browserLayout) {
                    Text(CraL10n.text("Sidebar tabs")).tag(BrowserLayout.sidebar)
                    Text(CraL10n.text("Top tabs and bookmarks")).tag(BrowserLayout.top)
                }
                .labelsHidden().frame(width: 210)
            }
            SettingsFootnote(CraL10n.text("Switch instantly without moving your tabs. The top bookmarks bar shows the current space’s favorites and pinned tabs. ⌘S shows or hides the sidebar."))
                .padding(.bottom, 10)
        }.settingsSearchTarget(CraL10n.text("Browser layout"))
    }
}
