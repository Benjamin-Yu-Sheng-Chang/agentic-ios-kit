import Foundation

/// The agent menu's search rules (the web UI's `composer/modelSearch.ts` and
/// `composer/effortSearch.ts`): "dsh 6.2 sol" finds dsh's GPT-6.2-Sol, and a trailing effort word
/// ("qwen med") picks the effort along with the model.

extension String {
    /// Lowercased whitespace-separated words.
    var fuzzyWords: [String] { lowercased().split(whereSeparator: { $0.isWhitespace }).filter { !$0.isEmpty }.map(String.init) }
}

/// Whether `needle`'s characters appear in order in `hay` ("astr" in "gpt-6.2-astra").
private func inOrder(_ hay: String, _ needle: String) -> Bool {
    var i = needle.startIndex
    for c in hay {
        if c == needle[i] {
            i = needle.index(after: i)
            if i == needle.endIndex { return true }
        }
    }
    return false
}

/// Whether every word of `search` matches `text`: as a substring of it, or with its characters in
/// order inside one word of it (so typos that skip letters still match, but "6.2" never matches
/// "6.1 ... 2" across words). Case-insensitive; an empty search matches everything.
public func modelFuzzyMatch(text: String, search: String) -> Bool {
    let hay = text.lowercased()
    let tokens = text.fuzzyWords
    return search.fuzzyWords.allSatisfy { w in hay.contains(w) || tokens.contains { inOrder($0, w) } }
}

/// The text a model is searched by: its harness, name, id and provider group.
public func modelSearchText(harness: String, name: String, id: String, group: String?) -> String {
    [harness, name, id, group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
}

/// One effort choice, as the menu's vocabulary lists them.
public struct EffortChoice: Hashable, Sendable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

/// A search split for the model list: `text` matches the models, `word` (when set) names the effort
/// to pick with the model.
public struct ModelSearchSplit: Equatable, Sendable {
    public let text: String
    public let word: String?
}

/// Splits a trailing effort word off `search`. A word is an effort when it is one's id or name, or
/// the start of exactly one's ("med" for Medium, "x" for Xhigh). It never takes the whole search:
/// "high" alone is a model search.
public func splitEffort(_ search: String, _ efforts: [EffortChoice]) -> ModelSearchSplit {
    let words = search.trimmingCharacters(in: .whitespaces).fuzzyWords
    guard words.count > 1, let word = words.last,
          efforts.contains(where: { effortMatches($0, word: word) }) else { return ModelSearchSplit(text: search, word: nil) }
    return ModelSearchSplit(text: words.dropLast().joined(separator: " "), word: word)
}

/// Whether `word` is `effort`'s id or name, or the start of it.
private func effortMatches(_ effort: EffortChoice, word: String) -> Bool {
    let w = word.lowercased()
    return [effort.id.lowercased(), effort.name.lowercased()]
        .contains { $0 == w || (w.count >= 2 && $0.hasPrefix(w)) || (w == "x" && $0.hasPrefix("x")) }
}

/// The effort `word` names among `efforts`: an exact id or name first, else the one that starts
/// with it; nil when none or more than one does.
public func effortFor(_ efforts: [EffortChoice], _ word: String) -> String? {
    let w = word.lowercased()
    let names: (EffortChoice) -> [String] = { [$0.id.lowercased(), $0.name.lowercased()] }
    if let exact = efforts.first(where: { names($0).contains(w) }) { return exact.id }
    let starts = efforts.filter { effortMatches($0, word: w) }
    return starts.count == 1 ? starts[0].id : nil
}

/// A model's short name: a provider prefix (`robertx/`) moves out of the chip into the menu.
public func shortModel(_ name: String) -> String {
    guard let slash = name.lastIndex(of: "/") else { return name }
    return String(name[name.index(after: slash)...])
}
