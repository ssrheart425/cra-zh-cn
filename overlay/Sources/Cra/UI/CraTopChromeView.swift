import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The existing native address/extension toolbar sits between two new presentation-only rows.
@MainActor
final class CraTopChromeView: NSView {
    private let tabs: NSHostingView<CraTopTabsRow>
    private let address: PaneToolbarView
    private let bookmarks: NSHostingView<CraTopBookmarksRow>

    init(store: SidebarStore, ui: SidebarUIState, actions: SidebarActions, favicons: FaviconCache) {
        tabs = NSHostingView(rootView: CraTopTabsRow(store: store, ui: ui, actions: actions, favicons: favicons))
        address = PaneToolbarView(paneTabID: nil, store: store, ui: ui, actions: actions)
        bookmarks = NSHostingView(rootView: CraTopBookmarksRow(store: store, ui: ui, actions: actions, favicons: favicons))
        super.init(frame: .zero)
        tabs.safeAreaRegions = []
        bookmarks.safeAreaRegions = []
        tabs.sizingOptions = []
        bookmarks.sizingOptions = []
        for view in [tabs, address, bookmarks] as [NSView] { addSubview(view) }
        setAccessibilityIdentifier("craTopChrome")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    override var isFlipped: Bool { true }
    override func layout() {
        super.layout()
        tabs.frame = NSRect(x: 0, y: 0, width: bounds.width, height: TopChromeLayout.tabsHeight)
        address.frame = NSRect(x: 8, y: TopChromeLayout.tabsHeight, width: max(0, bounds.width - 16), height: TopChromeLayout.addressHeight)
        bookmarks.frame = NSRect(x: 0, y: TopChromeLayout.tabsHeight + TopChromeLayout.addressHeight,
                                 width: bounds.width, height: TopChromeLayout.bookmarksHeight)
    }
}

private struct CraTopTabsRow: View {
    let store: SidebarStore
    let ui: SidebarUIState
    let actions: SidebarActions
    let favicons: FaviconCache

    private var space: Space { store.focusedSpace(window: ui.windowID) }
    private var selected: UUID? { store.selectedTabID(window: ui.windowID) }
    private var tabs: [SidebarItem] {
        let open = store.window(ui.windowID).topOpenPinnedTabs
        return store.visibleTabs(in: space.id).filter {
            !store.isPinned($0.id) || $0.id == selected || open.contains($0.id)
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            // Reserve the native traffic lights and a draggable area of the title bar.
            Color.clear.frame(width: 82).allowsHitTesting(false)
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 3) {
                        ForEach(tabs) { item in
                            tab(item).id(item.id)
                        }
                    }.padding(.horizontal, 2)
                }
                .onChange(of: selected) { _, id in
                    if let id { withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(id, anchor: .center) } }
                }
                .onAppear { if let selected { proxy.scrollTo(selected, anchor: .center) } }
            }
            Button { actions.openCommandBar(.newTab) } label: { Image(systemName: "plus").frame(width: 28, height: 30) }
                .buttonStyle(.plain).help(CraL10n.text("New Tab"))
                .accessibilityLabel(CraL10n.text("New Tab"))
            Menu {
                ForEach(tabs) { item in
                    Button { select(item) } label: {
                        Label(item.displayTitle, systemImage: item.id == selected ? "checkmark" : "globe")
                    }
                }
                if tabs.isEmpty { Text(CraL10n.text("No open tabs")) }
            } label: { Image(systemName: "chevron.down").frame(width: 24) }
                .menuStyle(.borderlessButton).fixedSize()
                .menuIndicator(.hidden)
                .help(CraL10n.text("All tabs"))
                .accessibilityLabel(CraL10n.text("All tabs"))
            Color.clear.frame(width: 20).allowsHitTesting(false)
        }
        .padding(.vertical, 5).padding(.trailing, 6)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.96))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(CraL10n.text("Top tab bar"))
    }

    private func select(_ item: SidebarItem) {
        ui.clearPicks()
        store.selectTab(item.id, in: space.id, window: ui.windowID)
    }

    private func tabContents(_ item: SidebarItem) -> some View {
        HStack(spacing: 0) {
            Button { select(item) } label: {
                HStack(spacing: 7) {
                    CraTopItemIcon(item: item, favicons: favicons)
                    Text(item.displayTitle).font(.system(size: 12)).lineLimit(1).truncationMode(.tail)
                    if item.tab?.muted == true { Image(systemName: "speaker.slash.fill").font(.system(size: 10)) }
                    if store.splitContaining(item.id) != nil { Image(systemName: "rectangle.split.2x1").font(.system(size: 10)) }
                }.padding(.leading, 10).frame(maxWidth: .infinity, alignment: .leading).frame(height: 30).contentShape(Rectangle())
            }.buttonStyle(.plain)
                .accessibilityLabel(item.displayTitle)
                .accessibilityAddTraits(item.id == selected ? [.isSelected] : [])
            Button { actions.closeTabFromItsMenu(item.id) } label: {
                Image(systemName: "xmark").font(.system(size: 9, weight: .semibold)).frame(width: 24, height: 28)
            }.buttonStyle(.plain).help(CraL10n.text("Close Tab"))
                .accessibilityLabel(CraL10n.text("Close Tab") + " " + item.displayTitle)
        }
    }

    private func tab(_ item: SidebarItem) -> some View {
        let active = item.id == selected
        let fill: Color = active ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.045)
        let border: Color = active ? Color.accentColor.opacity(0.45) : Color.clear
        let contents = tabContents(item).frame(width: 180, height: 32)
        let decorated = contents.background(RoundedRectangle(cornerRadius: 8).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(border, lineWidth: 1))
            .help(item.displayTitle + "\n" + (item.tab?.url ?? ""))
        let menu = decorated.contextMenu { tabMenu(item) }
        return menu.onDrag { NSItemProvider(object: item.id.uuidString as NSString) }
            .onDrop(of: [UTType.plainText.identifier], isTargeted: nil, perform: { providers in
                acceptDrop(providers, before: item)
            })
    }

    @ViewBuilder
    private func tabMenu(_ item: SidebarItem) -> some View {
        Button(CraL10n.text("Close Tab")) { actions.closeTabFromItsMenu(item.id) }
        Button(CraL10n.text("Duplicate Tab")) { _ = store.duplicateTab(item.id, window: ui.windowID, select: true) }
        Button(CraL10n.text("Move tab left")) { move(item, by: -1) }.disabled(!canMove(item, by: -1))
        Button(CraL10n.text("Move tab right")) { move(item, by: 1) }.disabled(!canMove(item, by: 1))
    }

    private func acceptDrop(_ providers: [NSItemProvider], before item: SidebarItem) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadObject(ofClass: NSString.self) { value, _ in
            guard let value = value as? String, let id = UUID(uuidString: value) else { return }
            Task { @MainActor in moveDroppedTab(id, before: item) }
        }
        return true
    }

    private func moveDroppedTab(_ id: UUID, before item: SidebarItem) {
        guard id != item.id, let from = store.item(id), let parent = item.parentID else { return }
        guard from.parentID == parent, store.item(parent)?.isSplit != true else { return }
        let siblings = store.children(of: parent)
        guard let index = siblings.firstIndex(where: { $0.id == item.id }) else { return }
        store.moveItem(id, to: parent, index: index)
    }

    private func canMove(_ item: SidebarItem, by offset: Int) -> Bool {
        guard let parent = item.parentID, store.item(parent)?.isSplit != true,
              let index = store.children(of: parent).firstIndex(where: { $0.id == item.id }) else { return false }
        return store.children(of: parent).indices.contains(index + offset)
    }

    private func move(_ item: SidebarItem, by offset: Int) {
        guard canMove(item, by: offset), let parent = item.parentID,
              let index = store.children(of: parent).firstIndex(where: { $0.id == item.id }) else { return }
        store.moveItem(item.id, to: parent, index: index + offset + (offset > 0 ? 1 : 0))
    }
}

private struct CraTopBookmarksRow: View {
    let store: SidebarStore
    let ui: SidebarUIState
    let actions: SidebarActions
    let favicons: FaviconCache
    private var space: Space { store.focusedSpace(window: ui.windowID) }
    private var bookmarks: [SidebarItem] {
        store.children(of: space.favoritesContainerID) + store.children(of: space.pinnedContainerID)
    }

    var body: some View {
        HStack(spacing: 10) {
            Menu {
                if !store.isStandalone(window: ui.windowID) {
                    ForEach(store.orderedSpaces) { s in
                        Button { store.focusSpace(s.id, window: ui.windowID) } label: {
                            Label(s.title, systemImage: s.id == space.id ? "checkmark" : "rectangle.stack")
                        }
                    }
                    Divider()
                    Button(CraL10n.text("New Space…")) { actions.newSpace() }
                    Button(CraL10n.text("Change Profile")) { actions.performAction("changeProfile") }
                }
                Button(CraL10n.text("Edit Theme…")) { actions.editSpaceTheme(space) }
            } label: {
                Label(space.title, systemImage: ui.isIncognito ? "eye.slash" : "rectangle.stack")
                    .font(.system(size: 12, weight: .medium)).lineLimit(1).frame(maxWidth: 135)
            }.menuStyle(.borderlessButton).fixedSize()
                .accessibilityLabel(CraL10n.text("Switch space") + " " + space.title)
            Divider().frame(height: 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(bookmarks) { item in
                        if item.isFolder || item.isSplit {
                            Menu {
                                CraTopBookmarkMenu(store: store, windowID: ui.windowID, parentID: item.id, depth: 0)
                            } label: {
                                Label(item.displayTitle, systemImage: item.isSplit ? "rectangle.split.2x1" : "folder")
                                    .lineLimit(1).frame(maxWidth: 150)
                            }.menuStyle(.borderlessButton).fixedSize()
                        } else if item.isTab {
                            Button { store.selectTab(item.id, in: space.id, window: ui.windowID) } label: {
                                HStack(spacing: 5) {
                                    CraTopItemIcon(item: item, favicons: favicons)
                                    Text(item.displayTitle).lineLimit(1).frame(maxWidth: 150)
                                }
                            }.buttonStyle(.plain).help(item.tab?.savedURL ?? item.displayTitle)
                        }
                    }
                    if bookmarks.isEmpty {
                        Text(CraL10n.text("Pin a tab with ⌘D to show it here")).foregroundStyle(.secondary)
                    }
                }.font(.system(size: 12)).frame(height: 30)
            }
            Button { actions.toggleLibrary() } label: { Image(systemName: "books.vertical").frame(width: 26, height: 26) }
                .buttonStyle(.plain).help(CraL10n.text("Library"))
                .accessibilityLabel(CraL10n.text("Library"))
        }
        .padding(.horizontal, 12)
        .frame(height: TopChromeLayout.bookmarksHeight)
        .background(Color(nsColor: .windowBackgroundColor).opacity(0.96))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(CraL10n.text("Top bookmarks bar"))
    }
}

private struct CraTopBookmarkMenu: View {
    let store: SidebarStore
    let windowID: UUID
    let parentID: UUID
    let depth: Int

    var body: some View {
        ForEach(store.children(of: parentID)) { item in
            if item.isTab {
                Button(item.displayTitle) { store.selectTab(item.id, window: windowID) }
            } else if (item.isFolder || item.isSplit), depth < 20 {
                Menu(item.displayTitle) {
                    CraTopBookmarkMenu(store: store, windowID: windowID, parentID: item.id, depth: depth + 1)
                }
            }
        }
    }
}

private struct CraTopItemIcon: View {
    let item: SidebarItem
    let favicons: FaviconCache
    var body: some View {
        Group {
            if let image = favicons.image(forKey: item.tab?.iconKey) {
                Image(nsImage: image).resizable().scaledToFit()
            } else { Image(systemName: "globe").resizable().scaledToFit().foregroundStyle(.secondary) }
        }.frame(width: 15, height: 15)
    }
}
