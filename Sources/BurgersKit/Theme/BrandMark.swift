import SwiftUI

/// The burgers mark: three stacked bars in a rounded square (the web UI's `mark.svg`).
public struct BrandMark: View {
    var size: CGFloat
    @Environment(\.kitTheme) private var theme

    public init(size: CGFloat = 36) {
        self.size = size
    }

    public var body: some View {
        let unit = size / 24
        ZStack {
            RoundedRectangle(cornerRadius: 6 * unit).inset(by: 1.5 * unit)
                .stroke(theme.foreground, lineWidth: 1.6 * unit)
            Path { p in
                for y in [8.5, 12, 15.5] {
                    p.move(to: CGPoint(x: 6.5 * unit, y: y * unit))
                    p.addLine(to: CGPoint(x: 17.5 * unit, y: y * unit))
                }
            }
            .stroke(theme.foreground, style: StrokeStyle(lineWidth: 1.8 * unit, lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// The menu button's glyph: two full lines over a half one.
struct MenuGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            for (y, width) in [(0.1, 1.0), (0.5, 1.0), (0.9, 0.5)] {
                p.move(to: CGPoint(x: 0, y: rect.height * y))
                p.addLine(to: CGPoint(x: rect.width * width, y: rect.height * y))
            }
        }
    }
}
