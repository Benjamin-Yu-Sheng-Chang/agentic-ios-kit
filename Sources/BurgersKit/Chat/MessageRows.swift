import SwiftUI
import UIKit

public struct UserBubble: View {
    let text: String
    @Environment(\.kitTheme) private var theme

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        HStack {
            Spacer(minLength: 48)
            Text(styled)
                .font(theme.bodyFont)
                .foregroundStyle(theme.foreground)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(theme.bubble, in: .rect(cornerRadius: theme.bubbleRadius))
                .contextMenu {
                    Button("Copy", systemImage: "doc.on.doc") { UIPasteboard.general.string = text }
                }
        }
    }

    /// A prompt that starts with a slash command shows the command semibold in the link color.
    private var styled: AttributedString {
        guard let split = splitSlashCommand(text) else { return AttributedString(text) }
        var command = AttributedString(split.command)
        command.foregroundColor = theme.link
        command.inlinePresentationIntent = .stronglyEmphasized
        return command + AttributedString(split.rest)
    }
}

public struct ReplyView: View {
    let text: String
    var showsActions: Bool
    @State private var copied = false
    @Environment(\.kitTheme) private var theme
    @Environment(\.kitFileOpener) private var files

    public init(text: String, showsActions: Bool = true) {
        self.text = text
        self.showsActions = showsActions
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            MarkdownView(text) { action in
                if case .openLink(let url) = action, let files, let path = files.link(url.absoluteString) { files.open(path) }
            }
            if showsActions {
                Button {
                    UIPasteboard.general.string = text
                    withAnimation(.snappy(duration: 0.2)) { copied = true }
                } label: {
                    Image(systemName: copied ? "checkmark" : "square.on.square")
                        .font(.system(size: 15, weight: copied ? .semibold : .regular))
                        .foregroundStyle(copied ? theme.success : theme.subtle)
                        .scaleEffect(copied ? 1.15 : 1)
                        .frame(width: 28, height: 28, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Copy reply")
                .task(id: copied) {
                    guard copied else { return }
                    try? await Task.sleep(for: .seconds(1.5))
                    withAnimation(.snappy(duration: 0.2)) { copied = false }
                }
            }
        }
    }
}

public struct ThoughtRow: View {
    let text: String
    @State private var open = false
    @Environment(\.kitTheme) private var theme

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FoldHeader(open: $open) {
                Image(systemName: "sparkles").foregroundStyle(theme.subtle)
                Text("Thinking").foregroundStyle(theme.muted)
            }
            if open {
                Text(text).font(.callout).foregroundStyle(theme.muted).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 10)
                    .overlay(alignment: .leading) { Rectangle().fill(theme.border).frame(width: 2) }
            }
        }
    }
}

public struct ToolRow: View {
    let title: String
    let status: String
    let input: String?
    let output: String?
    @State private var open = false
    @Environment(\.kitTheme) private var theme
    @Environment(\.kitFileOpener) private var files

    public init(title: String, status: String, input: String?, output: String?) {
        self.title = title
        self.status = status
        self.input = input
        self.output = output
    }

    private var hasDetail: Bool { !(input ?? "").isEmpty || !(output ?? "").isEmpty }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            FoldHeader(open: $open, enabled: hasDetail) {
                StatusIcon(status: status)
                Text(title).font(.system(size: 14, design: .monospaced)).foregroundStyle(theme.muted).lineLimit(1)
            }
            if let files, let path = files.path(input) {
                Button { files.open(path) } label: {
                    Label("Preview \((path as NSString).lastPathComponent)", systemImage: "doc.text.magnifyingglass")
                        .font(.system(size: 13)).foregroundStyle(theme.link)
                }
                .buttonStyle(.plain)
            }
            if open {
                if let input, !input.isEmpty { CodeBox(text: input) }
                if let output, !output.isEmpty { CodeBox(text: output) }
            }
        }
    }
}

public struct NoteRow: View {
    let text: String
    @Environment(\.kitTheme) private var theme

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text).font(.footnote).foregroundStyle(theme.subtle).frame(maxWidth: .infinity)
    }
}

public struct CodeBox: View {
    let text: String
    @Environment(\.kitTheme) private var theme

    public init(text: String) {
        self.text = text
    }

    public var body: some View {
        ScrollView(.horizontal) {
            Text(text.count > 4000 ? String(text.prefix(4000)) + "\n..." : text)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(theme.foreground)
                .textSelection(.enabled)
                .padding(10)
        }
        .scrollIndicators(.hidden)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.codeBackground, in: .rect(cornerRadius: theme.smallRadius))
        .overlay { RoundedRectangle(cornerRadius: theme.smallRadius).stroke(theme.border, lineWidth: 0.6) }
    }
}

struct FoldHeader<Label: View>: View {
    @Binding var open: Bool
    var enabled = true
    @ViewBuilder let label: () -> Label
    @Environment(\.kitTheme) private var theme

    var body: some View {
        Button {
            withAnimation(.snappy(duration: 0.2)) { open.toggle() }
        } label: {
            HStack(spacing: 8) {
                label()
                if enabled {
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(theme.subtle).rotationEffect(.degrees(open ? 90 : 0))
                }
                Spacer(minLength: 0)
            }
            .font(.system(size: 14))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}
