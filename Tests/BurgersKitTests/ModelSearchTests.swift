// The agent menu's search rules, on the web UI's own fixtures
// (webui/src/composer/effortSearch.test.ts and modelSearch's cases).

import Testing
@testable import BurgersKit

private let efforts = [
    EffortChoice(id: "low", name: "Low"), EffortChoice(id: "medium", name: "Medium"),
    EffortChoice(id: "high", name: "High"), EffortChoice(id: "xhigh", name: "Xhigh"),
    EffortChoice(id: "max", name: "Max"),
]

@Test func trailingEffortWordSplitsOffTheModelSearch() {
    #expect(splitEffort("qwen med", efforts) == ModelSearchSplit(text: "qwen", word: "med"))
    #expect(splitEffort("claude qwen xhigh", efforts) == ModelSearchSplit(text: "claude qwen", word: "xhigh"))
    #expect(splitEffort("sonnet 5.5", efforts) == ModelSearchSplit(text: "sonnet 5.5", word: nil))
}

@Test func effortWordAloneOrOneLetterStaysAModelSearch() {
    #expect(splitEffort("high", efforts).word == nil)
    #expect(splitEffort("qwen m", efforts).word == nil)
    #expect(splitEffort("qwen x", efforts).word == "x")
}

@Test func effortWordNamesOneEffortExactFirstElseAUniqueStart() {
    #expect(effortFor(efforts, "high") == "high")
    #expect(effortFor(efforts, "med") == "medium")
    #expect(effortFor(efforts, "x") == "xhigh")
    #expect(effortFor(efforts, "ma") == "max")
    #expect(effortFor(efforts, "zzz") == nil)
}

@Test func modelSearchMatchesEveryWord() {
    // "dsh 6.2 sol" finds dsh's GPT-6.2-Sol; "6.2" never matches "6.1 ... 2" across words.
    let text = modelSearchText(harness: "dsh", name: "GPT-6.2-Sol", id: #"["openai","gpt-6.2-sol"]"#, group: "OpenAI")
    #expect(modelFuzzyMatch(text: text, search: "dsh 6.2 sol"))
    #expect(modelFuzzyMatch(text: text, search: "astr"))
    #expect(!modelFuzzyMatch(text: modelSearchText(harness: "dsh", name: "GPT-6.1 Sol 2", id: "gpt-6.1", group: nil), search: "6.2"))
    #expect(modelFuzzyMatch(text: text, search: ""))
}

@Test func shortModelMovesTheProviderOutOfTheName() {
    #expect(shortModel("robertx/Qwen 3.8 Flash Next") == "Qwen 3.8 Flash Next")
    #expect(shortModel("gpt-6-astra") == "gpt-6-astra")
}
