import SwiftUI

/// A transcript. Follows the bottom as rows arrive.
public struct MessageList<Footer: View>: View {
    let items: [ChatItem]
    let working: Bool
    let footerKey: AnyHashable?
    @ViewBuilder let footer: () -> Footer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// `footerKey` changes when the footer does (a permission card shows up), which scrolls it into view.
    public init(items: [ChatItem], working: Bool = false, footerKey: AnyHashable? = nil, @ViewBuilder footer: @escaping () -> Footer) {
        self.items = items
        self.working = working
        self.footerKey = footerKey
        self.footer = footer
    }

    public var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 20) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        row(item, last: index == items.count - 1)
                    }
                    footer()
                    if working { WorkingMark() }
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding(.horizontal, 16).padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            // Not `defaultScrollAnchor(.bottom)`: on iOS 18 it can keep the lazy stack placing its rows forever.
            .onAppear { proxy.scrollTo("bottom", anchor: .bottom) }
            .onChange(of: items.last) { scrollToBottom(proxy) }
            .onChange(of: footerKey) { scrollToBottom(proxy) }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { proxy.scrollTo("bottom", anchor: .bottom) }
    }

    @ViewBuilder private func row(_ item: ChatItem, last: Bool) -> some View {
        switch item {
        case .user(_, let t): UserBubble(text: t).padding(.top, 8)
        case .reply(_, let t): ReplyView(text: t, showsActions: !(last && working))
        case .thought(_, let t): ThoughtRow(text: t)
        case .tool(_, _, let title, let status, let input, let output): ToolRow(title: title, status: status, input: input, output: output)
        case .note(_, let t): NoteRow(text: t)
        }
    }
}

extension MessageList where Footer == EmptyView {
    public init(items: [ChatItem], working: Bool = false) {
        self.init(items: items, working: working) { EmptyView() }
    }
}

struct WorkingMark: View {
    @State private var dim = false

    var body: some View {
        BrandMark(size: 20)
            .opacity(dim ? 0.35 : 1)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: dim)
            .onAppear { dim = true }
            .accessibilityLabel("Working")
    }
}

public struct EmptyChat<Below: View>: View {
    let greeting: String
    @ViewBuilder let below: () -> Below
    @Environment(\.kitTheme) private var theme

    public init(greeting: String, @ViewBuilder below: @escaping () -> Below) {
        self.greeting = greeting
        self.below = below
    }

    public var body: some View {
        VStack(spacing: 14) {
            Spacer()
            BrandMark(size: 36)
            Text(greeting).font(.system(size: 26, weight: .medium)).foregroundStyle(theme.foreground)
                .multilineTextAlignment(.center)
            below()
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
    }
}

extension EmptyChat where Below == EmptyView {
    public init(greeting: String) {
        self.init(greeting: greeting) { EmptyView() }
    }
}
