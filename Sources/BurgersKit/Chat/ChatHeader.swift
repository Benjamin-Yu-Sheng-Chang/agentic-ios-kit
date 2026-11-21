import SwiftUI

/// The top of a screen, without a navigation bar: the drawer button, a title with an optional
/// status line, and trailing buttons.
public struct ChatHeader<Trailing: View>: View {
    let title: String
    let status: String?
    let statusText: String?
    let onMenu: () -> Void
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.kitTheme) private var theme

    /// `status` colors the dot (`StatusTone`); `statusText` is shown next to it.
    public init(title: String, status: String? = nil, statusText: String? = nil, onMenu: @escaping () -> Void,
                @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.status = status
        self.statusText = statusText
        self.onMenu = onMenu
        self.trailing = trailing
    }

    public var body: some View {
        HStack(spacing: 10) {
            Button(action: onMenu) {
                MenuGlyph().stroke(theme.foreground.opacity(0.85), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .frame(width: 18, height: 16).frame(width: 44, height: 44).contentShape(.circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open sidebar")
            VStack(spacing: 2) {
                Text(title).font(.system(size: 16, weight: .semibold)).foregroundStyle(theme.foreground).lineLimit(1)
                if let statusText {
                    HStack(spacing: 5) {
                        if let status { StatusDot(status: status) }
                        Text(statusText).font(.caption).foregroundStyle(theme.muted).lineLimit(1)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            HStack(spacing: 8) { trailing() }.frame(minWidth: 44, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(theme.background)
        .zIndex(1)
    }
}

extension ChatHeader where Trailing == EmptyView {
    public init(title: String, status: String? = nil, statusText: String? = nil, onMenu: @escaping () -> Void) {
        self.init(title: title, status: status, statusText: statusText, onMenu: onMenu) { EmptyView() }
    }
}
