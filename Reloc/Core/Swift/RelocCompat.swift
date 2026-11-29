import SwiftUI

/// Compatibility shims so Reloc keeps running on iOS 15.0+.
/// The upstream deployment target is iOS 16.0; this fork lowers it to 15.0
/// while preserving identical behaviour on iOS 16 and newer.
enum RelocCompat {
    /// AppIntents is iOS 16+. On iOS 15 system shortcuts simply keep the
    /// parameters they were installed with; nothing to refresh.
    static func updateAppShortcutParameters() {
        if #available(iOS 16.0, *) {
            RelocAppShortcuts.updateAppShortcutParameters()
        }
    }

    /// ShapeStyle.gradient is iOS 16+. On iOS 15 fall back to a solid fill.
    static func iconBadgeFill(_ color: Color) -> AnyShapeStyle {
        if #available(iOS 16.0, *) {
            return AnyShapeStyle(color.gradient)
        }
        return AnyShapeStyle(color)
    }
}

extension View {
    /// NavigationStack (iOS 16+) with a stack-style NavigationView fallback for iOS 15.
    @ViewBuilder
    func relocNavigationStack<Content: View>(@ViewBuilder content: @escaping () -> Content) -> some View {
        if #available(iOS 16.0, *) {
            NavigationStack { content() }
        } else {
            NavigationView { content() }.navigationViewStyle(.stack)
        }
    }

    /// toolbarBackground(_:for:) is iOS 16+. iOS 15 keeps the default tab bar chrome.
    @ViewBuilder
    func relocToolbarBackgroundHidden() -> some View {
        if #available(iOS 16.0, *) {
            self.toolbarBackground(.hidden, for: .tabBar)
        } else {
            self
        }
    }

    /// presentationDetents/presentationDragIndicator are iOS 16+.
    /// iOS 15 shows the default large sheet.
    @ViewBuilder
    func relocSearchSheetDetents() -> some View {
        if #available(iOS 16.0, *) {
            self.presentationDetents([.fraction(0.62), .large])
                .presentationDragIndicator(.visible)
        } else {
            self
        }
    }

    /// ViewThatFits (iOS 16+) with a plain scroll fallback for iOS 15:
    /// the ScrollView already renders bare content untouched when it fits.
    @ViewBuilder
    func relocFitOrScroll<Content: View>(@ViewBuilder content: @escaping () -> Content) -> some View {
        if #available(iOS 16.0, *) {
            ViewThatFits(in: .vertical) {
                content()
                ScrollView { content() }
            }
        } else {
            ScrollView { content() }
        }
    }
}
