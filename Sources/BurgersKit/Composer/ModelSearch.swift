import Foundation

/// The agent menu's search rules (the web UI's `composer/modelSearch.ts` and
/// `composer/effortSearch.ts`).

extension String {
    var fuzzyWords: [String] { lowercased().split(whereSeparator: { $0.isWhitespace }).filter { !$0.isEmpty }.map(String.init) }
}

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

/// A word matches `text` as a substring, or with its characters in order inside one word of it
/// ("6.2" never matches "6.1 ... 2" across words). Case-insensitive.
public func modelFuzzyMatch(text: String, search: String) -> Bool {
    let hay = text.lowercased()
    let tokens = text.fuzzyWords
    return search.fuzzyWords.allSatisfy { w in hay.contains(w) || tokens.contains { inOrder($0, w) } }
}

public func modelSearchText(harness: String, name: String, id: String, group: String?) -> String {
    [harness, name, id, group].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
}

public struct EffortChoice: Hashable, Sendable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

/// `text` matches the models; `word` (when set) names the effort to pick with the model.
public struct ModelSearchSplit: Equatable, Sendable {
    public let text: String
    public let word: String?
}

/// Splits a trailing effort word off `search`. It never takes the whole search: "high" alone is a
/// model search.
public func splitEffort(_ search: String, _ efforts: [EffortChoice]) -> ModelSearchSplit {
    let words = search.trimmingCharacters(in: .whitespaces).fuzzyWords
    guard words.count > 1, let word = words.last,
          efforts.contains(where: { effortMatches($0, word: word) }) else { return ModelSearchSplit(text: search, word: nil) }
    return ModelSearchSplit(text: words.dropLast().joined(separator: " "), word: word)
}

private func effortMatches(_ effort: EffortChoice, word: String) -> Bool {
    let w = word.lowercased()
    return [effort.id.lowercased(), effort.name.lowercased()]
        .contains { $0 == w || (w.count >= 2 && $0.hasPrefix(w)) || (w == "x" && $0.hasPrefix("x")) }
}

public func effortFor(_ efforts: [EffortChoice], _ word: String) -> String? {
    let w = word.lowercased()
    let names: (EffortChoice) -> [String] = { [$0.id.lowercased(), $0.name.lowercased()] }
    if let exact = efforts.first(where: { names($0).contains(w) }) { return exact.id }
    let starts = efforts.filter { effortMatches($0, word: w) }
    return starts.count == 1 ? starts[0].id : nil
}

public func shortModel(_ name: String) -> String {
    guard let slash = name.lastIndex(of: "/") else { return name }
    return String(name[name.index(after: slash)...])
}
