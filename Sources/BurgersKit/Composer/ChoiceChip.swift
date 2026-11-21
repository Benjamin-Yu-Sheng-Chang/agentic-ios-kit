import SwiftUI

/// One pick of a list (a mode, a model, a folder).
public struct ChoiceOption: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    /// A second line in the picker.
    public let detail: String?

    public init(id: String, name: String, detail: String? = nil) {
        self.id = id
        self.name = name
        self.detail = detail
    }
}

/// How a chip stands out: modes that run without asking are a warning, ones with approvals a success.
public enum ChipTone: Sendable, Equatable {
    case plain, success, warning

    /// The tone of an agent mode by its id or name (the web UI's `modeTone`).
    public static func mode(_ mode: String) -> ChipTone {
        let m = mode.lowercased()
        if ["bypass", "full-access", "danger", "yolo"].contains(where: m.contains) { return .warning }
        if m.contains("auto") || m.range(of: #"accept.?edits"#, options: .regularExpression) != nil { return .success }
        return .plain
    }
}

/// Fuzzy match: every query character appears in order in the text, case-insensitive.
/// The rule of the web UI's palette, so "ros" finds "math-rosetta-stone".
public func fuzzyMatch(_ query: String, in text: String) -> Bool {
    let chars = Array(text.lowercased())
    var i = 0
    for c in query.lowercased() {
        guard let j = chars[i...].firstIndex(of: c) else { return false }
        i = j + 1
    }
    return true
}

/// A capsule in the composer showing the current pick; tapping it opens a sheet with the list.
public struct ChoiceChip: View {
    let title: String
    let options: [ChoiceOption]
    let current: String
    let systemImage: String?
    let tone: ChipTone
    /// The sheet gets a search bar; searches match `name` and `detail`.
    let searchable: Bool
    var onPick: (ChoiceOption) -> Void
    @State private var open = false
    @Environment(\.kitTheme) private var theme

    /// `current` is the picked option's id; `title` heads the sheet.
    public init(title: String, options: [ChoiceOption], current: String, systemImage: String? = nil,
                tone: ChipTone = .plain, searchable: Bool = false, onPick: @escaping (ChoiceOption) -> Void) {
        self.title = title
        self.options = options
        self.current = current
        self.systemImage = systemImage
        self.tone = tone
        self.searchable = searchable
        self.onPick = onPick
    }

    private var ink: Color {
        switch tone {
        case .plain: theme.foreground
        case .success: theme.success
        case .warning: theme.danger
        }
    }

    public var body: some View {
        Button { open = true } label: {
            HStack(spacing: 5) {
                if let systemImage { Image(systemName: systemImage).font(.system(size: 12)) }
                Text(options.first { $0.id == current }?.name ?? current).lineLimit(1)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold)).opacity(0.6)
            }
            .font(.system(size: 13))
            .foregroundStyle(ink)
            .padding(.horizontal, 11).frame(height: 32)
            .background(tone == .plain ? theme.bubble : ink.opacity(0.12), in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(options.count < 2)
        .accessibilityLabel(title)
        .sheet(isPresented: $open) {
            ChoiceSheet(title: title, options: options, current: current, searchable: searchable) { o in
                onPick(o)
                open = false
            }
        }
    }
}

/// A list of options with a check on the current one, in a half-height sheet.
struct ChoiceSheet: View {
    let title: String
    let options: [ChoiceOption]
    let current: String
    let searchable: Bool
    var onPick: (ChoiceOption) -> Void
    @State private var query = ""
    @Environment(\.kitTheme) private var theme

    private var shown: [ChoiceOption] {
        guard searchable, !query.trimmingCharacters(in: .whitespaces).isEmpty else { return options }
        return options.filter { fuzzyMatch(query, in: $0.name) || $0.detail.map { fuzzyMatch(query, in: $0) } ?? false }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(theme.foreground).padding(.top, 20)
            if searchable {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").font(.system(size: 14)).foregroundStyle(theme.subtle)
                    TextField("Search", text: $query)
                        .font(.system(size: 16)).foregroundStyle(theme.foreground)
                        .textFieldStyle(.plain).autocorrectionDisabled()
                    if !query.isEmpty {
                        Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(theme.subtle) }
                            .buttonStyle(.plain).accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 12).frame(height: 40)
                .background(theme.surface, in: .rect(cornerRadius: theme.smallRadius))
                .padding(.horizontal, 16)
            }
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(shown) { o in
                        Button { onPick(o) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(o.name).font(.system(size: 16)).foregroundStyle(theme.foreground)
                                    if let detail = o.detail {
                                        Text(detail).font(.system(size: 13)).foregroundStyle(theme.muted).lineLimit(2)
                                    }
                                }
                                Spacer()
                                if o.id == current { Image(systemName: "checkmark").foregroundStyle(theme.accent) }
                            }
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        if o.id != shown.last?.id { Divider().padding(.leading, 16) }
                    }
                    if shown.isEmpty {
                        Text("No match").font(.footnote).foregroundStyle(theme.subtle)
                            .padding(.vertical, 24).frame(maxWidth: .infinity)
                    }
                }
                .background(theme.surface, in: .rect(cornerRadius: theme.cardRadius))
                .padding(.horizontal, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.sidebar)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
