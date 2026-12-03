import SwiftUI

/// A transcript. Opens at its end, or with `pinned` (a prompt's id) at the top, and follows the
/// end until the user scrolls away; a button jumps back.
public struct MessageList<Footer: View>: View {
    let items: [ChatItem]
    let working: Bool
    let footerKey: AnyHashable?
    let pinned: Int?
    @ViewBuilder let footer: () -> Footer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var follow = ListFollow()
    @State private var placed = false

    /// A change of `footerKey` (a permission card shows up, a prompt was sent) scrolls to the end.
    /// A new `pinned` scrolls that row to the top.
    public init(items: [ChatItem], working: Bool = false, footerKey: AnyHashable? = nil, pinned: Int? = nil,
                @ViewBuilder footer: @escaping () -> Footer) {
        self.items = items
        self.working = working
        self.footerKey = footerKey
        self.pinned = pinned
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
            // Hidden until placed: the first frame of new content is laid out from the top.
            .opacity(placed || items.isEmpty ? 1 : 0)
            // Not `defaultScrollAnchor(.bottom)`: on iOS 18 it can keep the lazy stack placing its rows forever.
            .onScrollGeometryChange(for: CGFloat.self, of: { g in
                g.contentSize.height + g.contentInsets.bottom - (g.contentOffset.y + g.containerSize.height)
            }) { _, distance in
                update(proxy) { $0.metrics(distanceToEnd: distance) }
            }
            .onScrollPhaseChange { _, phase in
                update(proxy) { $0.phaseChanged(Self.phase(phase)) }
            }
            .onChange(of: items.isEmpty, initial: true) { _, empty in
                if empty { placed = false; return }
                let pin = pinned
                afterLayout(proxy) { $0.open(pin: pin) } then: {
                    afterLayout(proxy) { $0.restore } then: { placed = true }
                }
            }
            .onChange(of: pinned) { _, pin in
                guard !items.isEmpty else { return }
                afterLayout(proxy) { $0.pinChanged(pin) }
            }
            .onChange(of: footerKey) { afterLayout(proxy) { $0.jumpToEnd() } }
            .overlay(alignment: .bottom) {
                if placed && follow.showsJump {
                    JumpToEndButton { update(proxy) { $0.jumpToEnd() } }
                        .padding(.bottom, 12)
                }
            }
        }
    }

    private static func phase(_ p: ScrollPhase) -> ListFollow.Phase {
        switch p {
        case .idle: .idle
        case .animating: .animating
        default: .user
        }
    }

    /// Writes `follow` only when it changed: the geometry reports every frame of a scroll.
    private func update(_ proxy: ScrollViewProxy, _ change: (inout ListFollow) -> ListFollow.Move) {
        var next = follow
        let move = change(&next)
        if next != follow { follow = next }
        perform(move, proxy)
    }

    /// Rows that arrived in this update are laid out on the next runloop; scrolling now lands on the old end.
    private func afterLayout(_ proxy: ScrollViewProxy, _ change: @escaping (inout ListFollow) -> ListFollow.Move,
                             then done: @escaping () -> Void = {}) {
        DispatchQueue.main.async {
            update(proxy, change)
            done()
        }
    }

    private func perform(_ move: ListFollow.Move, _ proxy: ScrollViewProxy) {
        switch move {
        case .none: break
        case .end(let animated) where animated && !reduceMotion:
            withAnimation(.easeOut(duration: 0.25)) { proxy.scrollTo("bottom", anchor: .bottom) }
        case .end: proxy.scrollTo("bottom", anchor: .bottom)
        case .item(let id): proxy.scrollTo(id, anchor: .top)
        }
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
