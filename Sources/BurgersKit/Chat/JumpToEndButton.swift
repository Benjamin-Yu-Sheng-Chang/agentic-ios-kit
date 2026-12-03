import SwiftUI

struct JumpToEndButton: View {
    let action: () -> Void
    @Environment(\.kitTheme) private var theme

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.down")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(theme.foreground)
                .frame(width: 36, height: 36)
                .background(.bar, in: .circle)
                .overlay(Circle().strokeBorder(.separator, lineWidth: 0.5))
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Jump to latest")
        .accessibilityIdentifier("jump-to-latest")
    }
}
