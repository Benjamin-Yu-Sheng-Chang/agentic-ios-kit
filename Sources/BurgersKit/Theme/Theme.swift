import SwiftUI
import UIKit

/// The kit's colors, shapes and type. Every view reads it from the environment; set your own with
/// `.kitTheme(_:)`. The default is the burgers look (the web UI's `burgers.css`).
public struct KitTheme: Sendable {
    public var background: Color
    /// The drawer behind the main screen.
    public var sidebar: Color
    /// Cards: the composer, tool rows, sheets.
    public var surface: Color
    /// The user's message bubble.
    public var bubble: Color
    public var border: Color
    public var borderStrong: Color
    public var codeBackground: Color
    public var inlineCode: Color
    public var foreground: Color
    public var muted: Color
    public var subtle: Color
    public var accent: Color
    public var accentForeground: Color
    public var link: Color
    public var success: Color
    public var warning: Color
    public var warningBackground: Color
    public var danger: Color

    public var bodyFont: Font
    public var monoFont: Font
    public var smallRadius: CGFloat
    public var cardRadius: CGFloat
    public var bubbleRadius: CGFloat
    public var composerRadius: CGFloat

    public init(
        background: Color, sidebar: Color, surface: Color, bubble: Color, border: Color, borderStrong: Color,
        codeBackground: Color, inlineCode: Color, foreground: Color, muted: Color, subtle: Color, accent: Color,
        accentForeground: Color, link: Color, success: Color, warning: Color, warningBackground: Color, danger: Color,
        bodyFont: Font = .system(size: 17), monoFont: Font = .system(size: 14, design: .monospaced),
        smallRadius: CGFloat = 10, cardRadius: CGFloat = 16, bubbleRadius: CGFloat = 22, composerRadius: CGFloat = 26
    ) {
        self.background = background
        self.sidebar = sidebar
        self.surface = surface
        self.bubble = bubble
        self.border = border
        self.borderStrong = borderStrong
        self.codeBackground = codeBackground
        self.inlineCode = inlineCode
        self.foreground = foreground
        self.muted = muted
        self.subtle = subtle
        self.accent = accent
        self.accentForeground = accentForeground
        self.link = link
        self.success = success
        self.warning = warning
        self.warningBackground = warningBackground
        self.danger = danger
        self.bodyFont = bodyFont
        self.monoFont = monoFont
        self.smallRadius = smallRadius
        self.cardRadius = cardRadius
        self.bubbleRadius = bubbleRadius
        self.composerRadius = composerRadius
    }

    /// Cool greys with the burgers orange, light and dark.
    public static let burgers = KitTheme(
        background: Color(light: 0xffffff, dark: 0x141518),
        sidebar: Color(light: 0xf6f7f9, dark: 0x1a1b1f),
        surface: Color(light: 0xffffff, dark: 0x22242a),
        bubble: Color(light: 0xf1f3f6, dark: 0x25272d),
        border: Color(light: 0xe2e5ea, dark: 0x2b2d34),
        borderStrong: Color(light: 0xcbd0d8, dark: 0x424650),
        codeBackground: Color(light: 0xf6f7f9, dark: 0x1a1b1f),
        inlineCode: Color(light: 0xeef0f3, dark: 0x2a2c33),
        foreground: Color(light: 0x1b1e24, dark: 0xeceef2),
        muted: Color(light: 0x5a606b, dark: 0xa2a7b1),
        subtle: Color(light: 0x8a909b, dark: 0x737985),
        accent: Color(light: 0xd9480f, dark: 0xf76707),
        accentForeground: .white,
        link: Color(light: 0x2f6fdf, dark: 0x6ea2f7),
        success: Color(light: 0x178a3c, dark: 0x4fb467),
        warning: Color(light: 0x9a5b00, dark: 0xefb84c),
        warningBackground: Color(light: 0xfdf1dc, dark: 0x3d3017),
        danger: Color(light: 0xc92a2a, dark: 0xf06a5f))
}

extension EnvironmentValues {
    @Entry public var kitTheme = KitTheme.burgers
}

extension View {
    /// Draws the kit's views below this one with `theme`.
    public func kitTheme(_ theme: KitTheme) -> some View {
        environment(\.kitTheme, theme)
    }
}

extension Color {
    /// A color from `0xRRGGBB`.
    public init(hex: UInt32) {
        self.init(
            .sRGB, red: Double((hex >> 16) & 0xff) / 255, green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255)
    }

    /// A color that follows light and dark mode.
    public init(light: UInt32, dark: UInt32) {
        self.init(
            uiColor: UIColor { traits in
                UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
            })
    }
}
