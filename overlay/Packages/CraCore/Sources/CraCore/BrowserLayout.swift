import Foundation

/// The presentation changes, while the space/profile/tab model stays the same.
public enum BrowserLayout: String, Codable, CaseIterable, Sendable {
    case sidebar
    case top
}

public enum TopChromeLayout {
    public static let tabsHeight: Double = 42
    public static let addressHeight: Double = 40
    public static let bookmarksHeight: Double = 32
    public static var height: Double { tabsHeight + addressHeight + bookmarksHeight }

    public static func reservedHeight(layout: BrowserLayout, pageFullscreen: Bool) -> Double {
        layout == .top && !pageFullscreen ? height : 0
    }

    /// AppKit coordinates start at the bottom. Keep the bottom and side margins intact.
    public static func contentFrame(_ original: CGRect, reserving height: Double) -> CGRect {
        CGRect(x: original.minX, y: original.minY, width: original.width,
               height: max(0, original.height - max(0, height)))
    }
}

extension WindowSession {
    public func sidebarIsVisible(layout: BrowserLayout) -> Bool {
        layout == .top ? topSidebarVisible : sidebarVisible
    }

    public mutating func setSidebarVisible(_ visible: Bool, layout: BrowserLayout) {
        if layout == .top { topSidebarVisible = visible } else { sidebarVisible = visible }
    }
}
