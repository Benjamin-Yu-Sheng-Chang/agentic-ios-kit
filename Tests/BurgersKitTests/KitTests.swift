// The Markdown tests are adapted from claude-ios-ui (MIT); see THIRD_PARTY_NOTICES.md.

import Foundation
import Testing
@testable import BurgersKit

@Test func modeChipsWarnOnModesThatSkipApprovals() {
    #expect(ChipTone.mode("bypassPermissions") == .warning)
    #expect(ChipTone.mode("danger-full-access") == .warning)
    #expect(ChipTone.mode("acceptEdits") == .success)
    #expect(ChipTone.mode("auto") == .success)
    #expect(ChipTone.mode("default") == .plain)
    #expect(ChipTone.mode("plan") == .plain)
}

@Test func statusStringsMapToTones() {
    #expect(StatusTone("in_progress") == .working)
    #expect(StatusTone("completed") == .done)
    #expect(StatusTone("failed") == .failed)
    #expect(StatusTone("whatever") == .idle)
}

@Test func markdownParsesHeadingsRulesAndNestedInlineSemantics() {
    let doc = MarkdownDocumentModel(source: "## A **bold and *italic*** title\n\n---\n\nText with `code` and ~~old~~.")
    #expect(
        doc.blocks == [
            .heading(
                level: 2,
                content: [.text("A "), .strong([.text("bold and "), .emphasis([.text("italic")])]), .text(" title")]),
            .rule,
            .paragraph([.text("Text with "), .code("code"), .text(" and "), .strikethrough([.text("old")]), .text(".")])
        ])
}
@Test func markdownPreservesOrderedStartNestedListAndTaskState() {
    let doc = MarkdownDocumentModel(source: "3. Third\n   - Nested\n4. Fourth\n\n- [x] Done\n- [ ] Pending")
    guard case .list(let start, let items) = doc.blocks[0] else {
        Issue.record("Expected ordered list")
        return
    }
    #expect(start == 3)
    #expect(items.count == 2)
    #expect(
        items[0].blocks == [
            .paragraph([.text("Third")]), .list(start: nil, items: [.init(blocks: [.paragraph([.text("Nested")])])])
        ])
    guard case .list(_, let tasks) = doc.blocks[1] else {
        Issue.record("Expected task list")
        return
    }
    #expect(tasks.map(\.checked) == [true, false])
}
@Test func markdownQuotesRetainMultipleParagraphsAndLists() {
    let doc = MarkdownDocumentModel(source: "> One\n>\n> Two\n>\n> - Item")
    #expect(
        doc.blocks == [
            .quote([
                .paragraph([.text("One")]), .paragraph([.text("Two")]),
                .list(start: nil, items: [.init(blocks: [.paragraph([.text("Item")])])])
            ])
        ])
}
@Test func markdownCodePreservesWhitespaceAndDoesNotParseMarkup() {
    let source = "```swift\n  let value = \"**literal**\"\n\n```"
    #expect(
        MarkdownDocumentModel(source: source).blocks == [
            .code(language: "swift", content: "  let value = \"**literal**\"\n\n")
        ])
    #expect(
        MarkdownDocumentModel(source: "```python\nprint('streaming')").blocks == [
            .code(language: "python", content: "print('streaming')\n")
        ])
}

@Test func pathsAndURLsInInlineCodeAreCopyableButOtherCodeIsNot() {
    #expect(MarkdownCopy.isCopyablePath("/Users/ben/project/homelab/tmp/project/horse_racing/rounds.png"))
    #expect(MarkdownCopy.isCopyablePath("~/Library/Application Support/rex"))
    #expect(MarkdownCopy.isCopyablePath("./notes.md"))
    #expect(MarkdownCopy.isCopyablePath("crates/node/src/lib.rs"))
    #expect(MarkdownCopy.isCopyablePath("https://example.com/docs"))
    #expect(!MarkdownCopy.isCopyablePath("pnpm test"))
    #expect(!MarkdownCopy.isCopyablePath("harness"))
    #expect(!MarkdownCopy.isCopyablePath("//"))
    #expect(MarkdownCopy.linkTarget("#section") == nil)
}

@Test func aCopyTapCarriesItsTextThroughThePresentationURL() {
    let path = "/Users/ben/My Folder/rounds.png?v=1&x"
    let url = MarkdownAction.copyCode(path).presentationURL
    #expect(url.flatMap(MarkdownAction.decodePresentationURL) == .copyCode(path))
}
