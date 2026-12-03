import SwiftUI

struct CraLanguageCard: View {
    @AppStorage("CraInterfaceLanguage") private var language = "zh-Hans"

    var body: some View {
        SettingsCard {
            SettingsCardRow {
                Text(CraL10n.text("Interface language"))
            } trailing: {
                Picker(CraL10n.text("Interface language"), selection: $language) {
                    Text("简体中文").tag("zh-Hans")
                    Text("English").tag("en")
                }.labelsHidden().frame(width: 140)
            }
            SettingsFootnote(CraL10n.text("Applies after restarting Cra."))
                .padding(.bottom, 10)
            SettingsFootnote(CraL10n.text("Community builds receive updates from the project page."))
                .padding(.bottom, 10)
        }.settingsSearchTarget(CraL10n.text("Interface language"))
    }
}
