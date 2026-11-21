import SwiftUI

/// The drawer's top line: the app's name and plain buttons.
public struct DrawerHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.kitTheme) private var theme

    public init(title: String, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.trailing = trailing
    }

    public var body: some View {
        HStack(spacing: 8) {
            BrandMark(size: 24)
            Text(title).font(.system(size: 24, weight: .semibold)).foregroundStyle(theme.foreground)
            Spacer()
            trailing()
        }
        .padding(.horizontal, 20)
        .frame(height: 52)
    }
}

/// A titled group of drawer rows.
public struct DrawerSection<Content: View, Accessory: View>: View {
    let title: String
    @ViewBuilder let accessory: () -> Accessory
    @ViewBuilder let content: () -> Content
    @Environment(\.kitTheme) private var theme

    public init(_ title: String, @ViewBuilder accessory: @escaping () -> Accessory, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.accessory = accessory
        self.content = content
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title).font(.system(size: 14)).foregroundStyle(theme.subtle)
                Spacer()
                accessory()
            }
            .padding(.top, 18).padding(.bottom, 6)
            content()
        }
    }
}

extension DrawerSection where Accessory == EmptyView {
    public init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.init(title, accessory: { EmptyView() }, content: content)
    }
}

/// One drawer entry: an icon or a status dot, a title and an optional second line.
public struct DrawerRow: View {
    let title: String
    let subtitle: String?
    let systemImage: String?
    let status: String?
    let selected: Bool
    let action: () -> Void
    @Environment(\.kitTheme) private var theme

    public init(_ title: String, subtitle: String? = nil, systemImage: String? = nil, status: String? = nil,
                selected: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.status = status
        self.selected = selected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let systemImage {
                    Image(systemName: systemImage).font(.system(size: 16)).foregroundStyle(theme.muted).frame(width: 22)
                } else if let status {
                    StatusDot(status: status).frame(width: 22)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.system(size: 16)).foregroundStyle(theme.foreground).lineLimit(1)
                    if let subtitle {
                        Text(subtitle).font(.system(size: 12)).foregroundStyle(theme.subtle).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10).frame(minHeight: 44)
            .background(selected ? theme.bubble : .clear, in: .rect(cornerRadius: theme.smallRadius))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

/// The drawer's bottom line: a round button on the left (settings) and the main action.
public struct DrawerFooter: View {
    let leadingSymbol: String
    let leadingLabel: String
    let onLeading: () -> Void
    let actionTitle: String
    let onAction: () -> Void
    @Environment(\.kitTheme) private var theme

    public init(leadingSymbol: String, leadingLabel: String, onLeading: @escaping () -> Void, actionTitle: String,
                onAction: @escaping () -> Void) {
        self.leadingSymbol = leadingSymbol
        self.leadingLabel = leadingLabel
        self.onLeading = onLeading
        self.actionTitle = actionTitle
        self.onAction = onAction
    }

    public var body: some View {
        HStack {
            GlassIconButton(leadingSymbol, label: leadingLabel, action: onLeading)
            Spacer()
            Button(action: onAction) {
                Label(actionTitle, systemImage: "plus").font(.system(size: 16, weight: .medium))
                    .foregroundStyle(theme.accentForeground)
                    .padding(.horizontal, 18).frame(height: 46)
                    .background(theme.accent, in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20).padding(.bottom, 6)
    }
}
