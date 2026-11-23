import SwiftUI

/// An agent asking before it acts.
public struct PermissionPrompt: Identifiable, Hashable, Sendable {
    public struct Option: Identifiable, Hashable, Sendable {
        public let id: String
        public let name: String
        /// A refusal: drawn as the secondary button.
        public let rejects: Bool

        public init(id: String, name: String, rejects: Bool) {
            self.id = id
            self.name = name
            self.rejects = rejects
        }
    }

    public let id: String
    public let title: String
    /// What the agent wants to run or change, shown as code.
    public let detail: String?
    public let options: [Option]

    public init(id: String, title: String, detail: String?, options: [Option]) {
        self.id = id
        self.title = title
        self.detail = detail
        self.options = options
    }
}

/// A pending permission: what the agent wants and one button per answer.
public struct PermissionCard: View {
    let prompt: PermissionPrompt
    let onAnswer: (PermissionPrompt.Option) -> Void
    @Environment(\.kitTheme) private var theme

    public init(prompt: PermissionPrompt, onAnswer: @escaping (PermissionPrompt.Option) -> Void) {
        self.prompt = prompt
        self.onAnswer = onAnswer
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(prompt.title, systemImage: "hand.raised").font(.system(size: 15, weight: .semibold))
                .foregroundStyle(theme.foreground)
            if let detail = prompt.detail, !detail.isEmpty { CodeBox(text: detail) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { buttons }
                VStack(alignment: .leading, spacing: 8) { buttons }
            }
        }
        .padding(14)
        .background(theme.surface, in: .rect(cornerRadius: theme.cardRadius))
        .overlay { RoundedRectangle(cornerRadius: theme.cardRadius).stroke(theme.accent.opacity(0.5), lineWidth: 1) }
    }

    @ViewBuilder private var buttons: some View {
        ForEach(prompt.options) { o in
            Button { onAnswer(o) } label: {
                Text(o.name).font(.system(size: 14, weight: .medium)).lineLimit(1)
                    .padding(.horizontal, 14).frame(height: 34)
                    .foregroundStyle(o.rejects ? theme.foreground : theme.accentForeground)
                    .background(o.rejects ? theme.bubble : theme.accent, in: .capsule)
            }
            .buttonStyle(.plain)
        }
    }
}

/// Prompts waiting for the running turn (the web UI's `QueuedTab`s): clicking the text edits it,
/// a send runs it now (interrupting the turn) and an x removes it.
public struct QueueStrip: View {
    public struct Item: Identifiable, Hashable, Sendable {
        public let id: String
        public let text: String

        public init(id: String, text: String) {
            self.id = id
            self.text = text
        }
    }

    let items: [Item]
    let editingId: String?
    let onEdit: (Item) -> Void
    let onSendNow: (Item) -> Void
    let onRemove: (Item) -> Void
    @Environment(\.kitTheme) private var theme

    public init(items: [Item], editingId: String? = nil, onEdit: @escaping (Item) -> Void = { _ in },
                onSendNow: @escaping (Item) -> Void = { _ in }, onRemove: @escaping (Item) -> Void) {
        self.items = items
        self.editingId = editingId
        self.onEdit = onEdit
        self.onSendNow = onSendNow
        self.onRemove = onRemove
    }

    public var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(items) { q in
                    HStack(spacing: 8) {
                        Button { onEdit(q) } label: {
                            Text(q.text.split(separator: "\n", omittingEmptySubsequences: false).first.map(String.init) ?? q.text)
                                .lineLimit(1).font(.footnote)
                                .foregroundStyle(editingId == q.id ? theme.accent : theme.muted)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Edit queued message")
                        Spacer(minLength: 8)
                        Button { onSendNow(q) } label: { Image(systemName: "arrow.up").foregroundStyle(theme.subtle) }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Send now (interrupts the agent)")
                        Button { onRemove(q) } label: { Image(systemName: "xmark").foregroundStyle(theme.subtle) }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove queued prompt")
                    }
                    .padding(.horizontal, 8).padding(.vertical, 5)
                    .background(theme.bubble, in: .rect(cornerRadius: 8))
                }
            }
            .padding(.horizontal, 12)
        }
    }
}
