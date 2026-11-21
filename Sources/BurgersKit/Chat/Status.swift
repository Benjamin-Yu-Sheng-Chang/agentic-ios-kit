import SwiftUI

/// A tool call's status: a spinner while it works, a check or a cross when done.
public struct StatusIcon: View {
    let status: String
    @Environment(\.kitTheme) private var theme

    public init(status: String) {
        self.status = status
    }

    public var body: some View {
        switch StatusTone(status) {
        case .working: ProgressView().controlSize(.mini).frame(width: 16, height: 16)
        case .done: Image(systemName: "checkmark.circle").foregroundStyle(theme.success).frame(width: 16)
        case .failed: Image(systemName: "xmark.circle").foregroundStyle(theme.danger).frame(width: 16)
        case .idle: Image(systemName: "circle").foregroundStyle(theme.subtle).frame(width: 16)
        }
    }
}

/// A small dot in a status's color.
public struct StatusDot: View {
    let status: String
    @Environment(\.kitTheme) private var theme

    public init(status: String) {
        self.status = status
    }

    public var body: some View {
        Circle().fill(color).frame(width: 8, height: 8)
    }

    private var color: Color {
        switch StatusTone(status) {
        case .working: theme.accent
        case .done: theme.success
        case .failed: theme.danger
        case .idle: theme.subtle
        }
    }
}

/// An error or warning strip.
public struct Banner: View {
    let text: String
    var systemImage: String
    @Environment(\.kitTheme) private var theme

    public init(text: String, systemImage: String = "exclamationmark.triangle") {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        Label(text, systemImage: systemImage)
            .font(.footnote)
            .foregroundStyle(theme.warning)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.warningBackground, in: .rect(cornerRadius: theme.smallRadius))
    }
}
