import SwiftUI

/// A row of the agent menu (the web UI's `ui/AgentPicker`). A trailing effort word in the search
/// ("qwen med") picks the effort along with the model.
public struct ModelRow: Identifiable, Hashable, Sendable {
    public let id: String
    /// The display name; a provider prefix moves out (see `shortModel`).
    public let label: String
    /// What the search box matches: harness, name, id and group.
    public let textValue: String
    /// A second line under the label (provider group and id).
    public let description: String?
    /// The effort the model starts on, or the harness.
    public let detail: String?
    public let current: Bool
    /// The effort a search's trailing word names on this row ("med" in "qwen med").
    public let typedEffort: String?
    public let efforts: [EffortChoice]?
    /// The effort the row starts on.
    public let effortSelected: String?
    /// The id shown as "default" in the row's effort submenu.
    public let effortDefault: String?

    public init(id: String, label: String, textValue: String, description: String? = nil, detail: String? = nil,
                current: Bool = false, typedEffort: String? = nil, efforts: [EffortChoice]? = nil,
                effortSelected: String? = nil, effortDefault: String? = nil) {
        self.id = id
        self.label = label
        self.textValue = textValue
        self.description = description
        self.detail = detail
        self.current = current
        self.typedEffort = typedEffort
        self.efforts = efforts
        self.effortSelected = effortSelected
        self.effortDefault = effortDefault
    }
}

/// The models of one harness.
public struct ModelSection: Identifiable, Sendable {
    public let id: String
    public let title: String?
    public let rows: [ModelRow]

    public init(id: String, title: String? = nil, rows: [ModelRow]) {
        self.id = id
        self.title = title
        self.rows = rows
    }
}

public struct EffortSection: Sendable {
    public let label: String?
    /// The chosen effort's index in `options` (drives the chip's bars).
    public let level: Int?
    public let options: [EffortChoice]
    public let selected: String?
    /// The id shown as "default" in the list.
    public let defaultId: String?
    public let note: String

    public init(label: String?, level: Int?, options: [EffortChoice], selected: String?, defaultId: String? = nil,
                note: String) {
        self.label = label
        self.level = level
        self.options = options
        self.selected = selected
        self.defaultId = defaultId
        self.note = note
    }
}

public struct AgentPicker: View {
    let chipLabel: String
    let disabled: Bool
    /// The chip's effort; `muted` marks it as the model's default.
    let effortChip: (label: String, level: Int, of: Int, muted: Bool)?
    let sections: [ModelSection]
    /// The search's effort vocabulary (every section's rows plus the Effort section).
    let effortVocabulary: [EffortChoice]
    let effort: EffortSection?
    var onOpen: () -> Void
    /// `(section id, model id, effort picked by a search word, a row's own effort submenu, the Effort section)`.
    /// The Effort section's pick has an empty section id.
    var onPick: (String, String, String?, String?, String?) -> Void
    @State private var open = false
    @State private var query = ""
    @State private var expanded: String?
    @Environment(\.kitTheme) private var theme

    public init(chipLabel: String, disabled: Bool = false,
                effortChip: (label: String, level: Int, of: Int, muted: Bool)? = nil,
                sections: [ModelSection], effortVocabulary: [EffortChoice] = [], effort: EffortSection? = nil,
                onOpen: @escaping () -> Void = {},
                onPick: @escaping (_ section: String, _ id: String, _ searchEffort: String?, _ rowEffort: String?, _ effortSection: String?) -> Void) {
        self.chipLabel = chipLabel
        self.disabled = disabled
        self.effortChip = effortChip
        self.sections = sections
        self.effortVocabulary = effortVocabulary
        self.effort = effort
        self.onOpen = onOpen
        self.onPick = onPick
    }

    private var split: ModelSearchSplit { splitEffort(query, effortVocabulary) }

    private var searching: Bool { !split.text.trimmingCharacters(in: .whitespaces).isEmpty }

    private var visibleSections: [ModelSection] {
        guard searching else { return sections }
        return sections.compactMap { s in
            let rows = s.rows.filter { modelFuzzyMatch(text: $0.textValue, search: split.text) }
            return rows.isEmpty ? nil : ModelSection(id: s.id, title: s.title, rows: rows)
        }
    }

    private func pick(_ row: ModelRow, in section: ModelSection) {
        commit(section.id, row.id, searchEffort: row.typedEffort.flatMap { effortFor(effortVocabulary, $0) })
    }

    private func commit(_ section: String, _ id: String, searchEffort: String? = nil, rowEffort: String? = nil, sectionEffort: String? = nil) {
        onPick(section, id, searchEffort, rowEffort, sectionEffort)
        query = ""
        expanded = nil
        open = false
    }

    public var body: some View {
        Button {
            open = true
            onOpen()
        } label: {
            HStack(spacing: 5) {
                Text(chipLabel).lineLimit(1)
                if let effortChip {
                    HStack(spacing: 3) {
                        EffortBars(level: effortChip.level, of: effortChip.of)
                        Text(effortChip.label)
                    }
                    .foregroundStyle(effortChip.muted ? theme.muted : theme.foreground)
                    .padding(.leading, 4)
                }
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold)).opacity(0.6)
            }
            .font(.system(size: 13))
            .foregroundStyle(theme.foreground)
            .padding(.horizontal, 11).frame(height: 32)
            .background(theme.bubble, in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .accessibilityLabel("Agent")
        .sheet(isPresented: $open) { menu }
    }

    private var menu: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 14)).foregroundStyle(theme.subtle)
                TextField("Search models, e.g. dsh 6.2 sol or qwen high", text: $query)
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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(visibleSections) { section in
                        if let title = section.title {
                            Text(title.uppercased())
                                .font(.system(size: 11, weight: .semibold)).foregroundStyle(theme.subtle)
                                .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 4)
                        }
                        ForEach(section.rows) { row in rowView(row, in: section) }
                    }
                    if visibleSections.isEmpty {
                        Text("No match").font(.footnote).foregroundStyle(theme.subtle)
                            .padding(.vertical, 24).frame(maxWidth: .infinity)
                    }
                    if let effort {
                        Divider().padding(.horizontal, 16).padding(.vertical, 8)
                        effortRow(effort)
                    }
                }
                .background(theme.surface, in: .rect(cornerRadius: theme.cardRadius))
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .padding(.top, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.sidebar)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func rowView(_ row: ModelRow, in section: ModelSection) -> some View {
        // Sections may share model ids ("default"): a row's submenu opens by section and id.
        let key = "\(section.id)\n\(row.id)"
        return VStack(spacing: 0) {
            Button {
                if row.efforts != nil && row.typedEffort == nil && !searching {
                    withAnimation(.snappy(duration: 0.2)) { expanded = expanded == key ? nil : key }
                } else {
                    pick(row, in: section)
                }
            } label: {
                HStack(spacing: 8) {
                    Text(row.label).font(.system(size: 16))
                        .fontWeight(row.current ? .semibold : .regular)
                        .foregroundStyle(theme.foreground)
                        .lineLimit(1).layoutPriority(1)
                    if let d = row.description {
                        Text(d).font(.system(size: 13)).foregroundStyle(theme.muted)
                            .lineLimit(1).truncationMode(.middle)
                    }
                    Spacer(minLength: 8)
                    if let detail = row.detail {
                        Text(detail).font(.system(size: 12)).foregroundStyle(theme.subtle).lineLimit(1)
                    }
                    if row.current {
                        Image(systemName: "checkmark").font(.system(size: 12)).foregroundStyle(theme.accent)
                    }
                    if row.efforts != nil && row.typedEffort == nil && !searching {
                        Image(systemName: expanded == key ? "chevron.up" : "chevron.right")
                            .font(.system(size: 10, weight: .semibold)).foregroundStyle(theme.subtle)
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(row.detail.map { "\(row.label), \($0)" } ?? row.label)
            if expanded == key, let efforts = row.efforts {
                VStack(spacing: 0) {
                    Text("\(row.label) starts on:")
                        .font(.system(size: 12)).foregroundStyle(theme.subtle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28).padding(.top, 8)
                    ForEach(efforts, id: \.id) { e in
                        Button { commit(section.id, row.id, rowEffort: e.id) } label: {
                            HStack {
                                Text(e.name).font(.system(size: 15)).foregroundStyle(theme.foreground)
                                if e.id == row.effortDefault { Text("default").font(.system(size: 12)).foregroundStyle(theme.subtle) }
                                Spacer()
                                if e.id == row.effortSelected { Image(systemName: "checkmark").font(.system(size: 11)).foregroundStyle(theme.accent) }
                            }
                            .padding(.horizontal, 28).padding(.vertical, 10)
                            .background(theme.bubble.opacity(0.5))
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private func effortRow(_ section: EffortSection) -> some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.snappy(duration: 0.2)) { expanded = expanded == "effort" ? nil : "effort" }
            } label: {
                HStack {
                    Text("Effort").font(.system(size: 16)).foregroundStyle(theme.foreground)
                    Spacer()
                    if let label = section.label { Text(label).font(.system(size: 12)).foregroundStyle(theme.subtle) }
                    Image(systemName: expanded == "effort" ? "chevron.up" : "chevron.right")
                        .font(.system(size: 10, weight: .semibold)).foregroundStyle(theme.subtle)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            if expanded == "effort" {
                VStack(spacing: 0) {
                    Text(section.note)
                        .font(.system(size: 12)).foregroundStyle(theme.subtle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28).padding(.top, 8)
                    ForEach(section.options, id: \.id) { e in
                        Button { commit("", "", sectionEffort: e.id) } label: {
                            HStack {
                                Text(e.name).font(.system(size: 15)).foregroundStyle(theme.foreground)
                                if e.id == section.defaultId { Text("default").font(.system(size: 12)).foregroundStyle(theme.subtle) }
                                Spacer()
                                if e.id == section.selected { Image(systemName: "checkmark").font(.system(size: 11)).foregroundStyle(theme.accent) }
                            }
                            .padding(.horizontal, 28).padding(.vertical, 10)
                            .background(theme.bubble.opacity(0.5))
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .transition(.opacity)
            }
        }
    }
}

/// Effort as rising bars. The web UI's `ui/EffortBars`.
struct EffortBars: View {
    let level: Int
    let of: Int
    @Environment(\.kitTheme) private var theme

    var body: some View {
        let bars = 4
        let filled = of > 1 ? max(1, min(bars, Int((Double(level + 1) / Double(of) * Double(bars)).rounded()))) : bars
        HStack(alignment: .bottom, spacing: 1.5) {
            ForEach(0..<bars, id: \.self) { i in
                Rectangle()
                    .frame(width: 2.5, height: 3 + CGFloat(i) * 3)
                    .opacity(i < filled ? 1 : 0.3)
            }
        }
        .frame(height: 12)
        .foregroundStyle(theme.foreground)
        .accessibilityHidden(true)
    }
}
