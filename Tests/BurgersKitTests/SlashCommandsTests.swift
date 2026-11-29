// The composer's slash command rules, on a folder's project skills (`fixtures/composer/commands.json`,
// written by the fake crate's tests from fixtures/skills; the web UI's component test loads it too).

import Foundation
import Testing
@testable import BurgersKit

private struct Served: Decodable { let name: String; let description: String }

private func served() throws -> [SlashCommandItem] {
    var root = URL(fileURLWithPath: #filePath)
    for _ in 0..<5 { root.deleteLastPathComponent() }
    let data = try Data(contentsOf: root.appendingPathComponent("fixtures/composer/commands.json"))
    return try JSONDecoder().decode([Served].self, from: data).map { SlashCommandItem(name: $0.name, description: $0.description) }
}

@Test func typingSlashListsTheCommandsStartingWithIt() throws {
    let commands = try served()
    #expect(slashSuggestions("/", commands)?.count == commands.count)
    #expect(slashSuggestions("/rust", commands)?.map(\.name) == ["rust-style"])
    #expect(slashSuggestions("/rust-style ", commands) == nil, "a space ends the name")
    #expect(slashSuggestions("/zzz", commands) == nil)
    #expect(slashSuggestions("rust", commands) == nil)
}

@Test func thePromptsLeadingCommandIsTheChip() throws {
    let commands = try served()
    let picked = try #require(slashSuggestions("/rust", commands)?.first)
    #expect(typedSlashCommand(slashInsert(picked) + "check crates/harness", commands)?.name == "rust-style")
    #expect(typedSlashCommand("/rust", commands) == nil, "a partial name is still being typed")
    #expect(typedSlashCommand("use /rust-style", commands) == nil)
    #expect(SlashCommandItem(name: "/review", description: "").name == "review")
}

@Test func aSentPromptsLeadingCommandIsSplitOffForStyling() {
    #expect(splitSlashCommand("/review the auth change").map { [$0.command, $0.rest] } == ["/review", " the auth change"])
    #expect(splitSlashCommand("/compact").map { [$0.command, $0.rest] } == ["/compact", ""])
    #expect(splitSlashCommand("/plugin:skill\nmore").map { [$0.command, $0.rest] } == ["/plugin:skill", "\nmore"])
    #expect(splitSlashCommand("/tmp/out.txt is empty") == nil, "a path is not a command")
    #expect(splitSlashCommand("run /review") == nil)
    #expect(splitSlashCommand("/ alone") == nil)
}
