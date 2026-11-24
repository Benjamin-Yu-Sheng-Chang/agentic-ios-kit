import SwiftUI

/// The plain label of a `Menu` in a header.
public struct GlassIcon: View {
    let symbol: String
    @Environment(\.kitTheme) private var theme

    public init(_ symbol: String) {
        self.symbol = symbol
    }

    public var body: some View {
        Image(systemName: symbol).font(.system(size: 18)).foregroundStyle(theme.foreground)
            .frame(width: 44, height: 44).contentShape(.circle)
    }
}

public struct GlassIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    public init(_ symbol: String, label: String, action: @escaping () -> Void) {
        self.symbol = symbol
        self.label = label
        self.action = action
    }

    public var body: some View {
        Button(action: action) { GlassIcon(symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}
