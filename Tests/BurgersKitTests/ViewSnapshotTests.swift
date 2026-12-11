// Image snapshots of kit views, light and dark. References live in `__Snapshots__/` and were recorded on
// the iPhone 16 simulator on iOS 27.2; another device or OS renders text differently and fails them.
// Re-record after a deliberate look change with SNAPSHOT_TESTING_RECORD=all (ios/kit/README.md).

import SnapshotTesting
import SwiftUI
import Testing
@testable import BurgersKit

@MainActor
private func snap<V: View>(_ view: V, width: CGFloat = 393, named name: String,
                           fileID: StaticString = #fileID, file: StaticString = #filePath,
                           testName: String = #function, line: UInt = #line, column: UInt = #column) {
    for style in [UIUserInterfaceStyle.light, .dark] {
        let framed = view.padding(12).frame(width: width).background(KitTheme.burgers.background)
        assertSnapshot(of: framed, as: .image(layout: .sizeThatFits, traits: .init(userInterfaceStyle: style)),
                       named: "\(name)-\(style == .dark ? "dark" : "light")",
                       fileID: fileID, file: file, testName: testName, line: line, column: column)
    }
}

@MainActor @Test func userBubbleShowsASlashCommandApart() {
    snap(VStack(spacing: 8) {
        UserBubble(text: "/pticket draft a ticket for the sidebar")
        UserBubble(text: "Plain prompt that wraps onto a second line because it is long enough to wrap")
    }, named: "bubbles")
}

@MainActor @Test func permissionCardStacksButtonsThatDoNotFit() {
    let prompt = PermissionPrompt(id: "p1", title: "Run cargo test -p burgers-node", detail: "cargo test -p burgers-node --lib",
                                  options: [.init(id: "a", name: "Allow once", rejects: false),
                                            .init(id: "b", name: "Always allow in this folder", rejects: false),
                                            .init(id: "c", name: "Reject", rejects: true)])
    snap(PermissionCard(prompt: prompt) { _ in }, named: "permission")
}

@MainActor @Test func choiceChipShowsThePickedOptionInItsTone() {
    let modes = [ChoiceOption(id: "default", name: "Default"), ChoiceOption(id: "bypass", name: "Bypass permissions")]
    snap(HStack {
        ChoiceChip(title: "Mode", options: modes, current: "default") { _ in }
        ChoiceChip(title: "Mode", options: modes, current: "bypass", systemImage: "bolt", tone: .mode("bypassPermissions")) { _ in }
        Spacer()
    }, named: "chips")
}

@MainActor @Test func pathsAndLinksInMessagesHaveACopyGlyph() {
    snap(MarkdownView("It's saved at `/Users/ben/project/homelab/tmp/project/horse_racing/rounds.png`. Run `pnpm test`, "
                      + "then see [the docs](https://example.com/docs)."), named: "copy")
}
