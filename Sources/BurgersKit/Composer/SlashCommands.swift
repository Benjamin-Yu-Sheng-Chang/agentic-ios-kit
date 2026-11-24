import SwiftUI

/// One slash command the composer offers (a skill or custom command of the folder, or the live
/// agent's own), as the web UI's `composer/commandTriggers.ts` lists them.
public struct SlashCommandItem: Hashable, Sendable, Identifiable {
    /// Without the leading `/`.
    public let name: String
    public let description: String
    public var id: String { name }

    public init(name: String, description: String) {
        self.name = String(name.drop(while: { $0 == "/" }))
        self.description = description
    }
}

/// The commands whose name starts with what follows a leading `/` in `text`, while that is the
/// whole text (no space yet): the menu is open. `nil` when the text does not start a command.
public func slashSuggestions(_ text: String, _ commands: [SlashCommandItem]) -> [SlashCommandItem]? {
    guard text.hasPrefix("/"), !text.contains(where: { $0.isWhitespace }) else { return nil }
    let query = text.dropFirst().lowercased()
    let found = commands.filter { $0.name.lowercased().hasPrefix(query) }
    return found.isEmpty ? nil : found
}

/// The command `text` starts with (`/<name>` then whitespace or the end), when `commands` has it.
public func typedSlashCommand(_ text: String, _ commands: [SlashCommandItem]) -> SlashCommandItem? {
    let trimmed = text.drop(while: { $0.isWhitespace })
    guard trimmed.hasPrefix("/") else { return nil }
    let name = trimmed.dropFirst().prefix(while: { !$0.isWhitespace })
    return commands.first { $0.name == name }
}

/// The slash command `text` starts with (`/name`, then whitespace or the end) and the text after it,
/// as the web UI's `splitCommand`. A name holds no further slash, so a path is not a command.
public func splitSlashCommand(_ text: String) -> (command: String, rest: String)? {
    guard text.hasPrefix("/") else { return nil }
    let name = text.dropFirst().prefix(while: { !$0.isWhitespace })
    guard let first = name.first, first.isASCII, first.isLetter,
          name.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber || "_.:-".contains($0)) }) else { return nil }
    let end = text.index(after: text.startIndex)
    let cut = text.index(end, offsetBy: name.count)
    return (String(text[..<cut]), String(text[cut...]))
}

/// The text a picked suggestion leaves in the box: `/<name> `.
public func slashInsert(_ item: SlashCommandItem) -> String { "/\(item.name) " }

/// The suggestions above the composer while a command is typed; a tap picks one.
public struct SlashSuggestions: View {
    let items: [SlashCommandItem]
    let onPick: (SlashCommandItem) -> Void
    @Environment(\.kitTheme) private var theme

    public init(items: [SlashCommandItem], onPick: @escaping (SlashCommandItem) -> Void) {
        self.items = items
        self.onPick = onPick
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(items) { item in
                    Button { onPick(item) } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("/\(item.name)").font(theme.monoFont).foregroundStyle(theme.foreground)
                            if !item.description.isEmpty {
                                Text(item.description).font(.footnote).foregroundStyle(theme.muted).lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("/\(item.name)")
                }
            }
        }
        .frame(maxHeight: 220)
        .fixedSize(horizontal: false, vertical: true)
        .background(theme.surface, in: .rect(cornerRadius: theme.cardRadius))
        .overlay { RoundedRectangle(cornerRadius: theme.cardRadius).stroke(theme.border, lineWidth: 0.7) }
        .padding(.horizontal, 12).padding(.bottom, 6)
    }
}

/// The pill naming the command the prompt starts with, and what it does.
public struct SlashCommandChip: View {
    let item: SlashCommandItem
    @Environment(\.kitTheme) private var theme

    public init(item: SlashCommandItem) { self.item = item }

    public var body: some View {
        HStack(spacing: 6) {
            Text("/\(item.name)").font(theme.monoFont).fontWeight(.semibold).foregroundStyle(theme.link)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(theme.bubble, in: .rect(cornerRadius: theme.smallRadius))
            if !item.description.isEmpty {
                Text(item.description).font(.footnote).foregroundStyle(theme.muted).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18).padding(.bottom, 4)
    }
}
