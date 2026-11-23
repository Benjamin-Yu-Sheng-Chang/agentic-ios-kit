// The agent menu's rules, on the fixtures the web UI's tests load too (`fixtures/composer`).

import Foundation
import Testing
@testable import BurgersKit

private func fixture<T: Decodable>(_ name: String) throws -> T {
    var root = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { root.deleteLastPathComponent() }
    return try JSONDecoder().decode(T.self, from: Data(contentsOf: root.appendingPathComponent("fixtures/composer/\(name)")))
}

private struct ModelSearchFixture: Decodable {
    struct Model: Decodable { let harness, name, id: String; let group: String? }
    struct Find: Decodable { let search: String; let matches: [Int] }
    struct Text: Decodable { let text, search: String; let match: Bool }
    let models: [Model]
    let find: [Find]
    let texts: [Text]
}

private struct EffortWordFixture: Decodable {
    struct Effort: Decodable { let id, name: String }
    struct Split: Decodable { let search, text: String; let word: String? }
    struct Name: Decodable { let word: String; let effort: String? }
    let efforts: [Effort]
    let split: [Split]
    let names: [Name]
}

private struct SwitchWarningFixture: Decodable {
    struct Who: Decodable { let harness, model: String }
    struct Case: Decodable { let picked, session, pending: Who; let warning: String? }
    let cases: [Case]
}

@Test func modelSearchMatchesEveryWord() throws {
    let f: ModelSearchFixture = try fixture("model-search.json")
    let texts = f.models.map { modelSearchText(harness: $0.harness, name: $0.name, id: $0.id, group: $0.group) }
    for c in f.find {
        #expect(texts.indices.filter { modelFuzzyMatch(text: texts[$0], search: c.search) } == c.matches, "\(c.search)")
    }
    for c in f.texts { #expect(modelFuzzyMatch(text: c.text, search: c.search) == c.match, "\(c.search)") }
}

@Test func trailingEffortWordSplitsOffAndNamesOneEffort() throws {
    let f: EffortWordFixture = try fixture("effort-word.json")
    let efforts = f.efforts.map { EffortChoice(id: $0.id, name: $0.name) }
    for c in f.split { #expect(splitEffort(c.search, efforts) == ModelSearchSplit(text: c.text, word: c.word), "\(c.search)") }
    for c in f.names { #expect(effortFor(efforts, c.word) == c.effort, "\(c.word)") }
}

@Test func pickWarnsWhenItStartsANewSessionOrLosesTheCache() throws {
    let f: SwitchWarningFixture = try fixture("switch-warning.json")
    let pick = { (w: SwitchWarningFixture.Who) in MenuPick(harness: w.harness, model: w.model) }
    for c in f.cases {
        #expect(switchWarning(pick(c.picked), session: pick(c.session), pending: pick(c.pending))?.rawValue == c.warning)
    }
}

@Test func shortModelMovesTheProviderOutOfTheName() {
    #expect(shortModel("robertx/Qwen 3.8 Flash Next") == "Qwen 3.8 Flash Next")
    #expect(shortModel("gpt-6-astra") == "gpt-6-astra")
}
