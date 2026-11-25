# BurgersKit

SwiftUI views for an agent chat app on iPhone, with the layout of the Claude app and the look of burgers:
a transcript with Markdown and highlighted code, thinking and tool-call rows, permission cards, a composer
card with choice chips, and a drawer that pushes the screen aside. The burgers iOS app (`../Burgers`) is
built from it, the way the web UI is built from `agentic-ui-kit`.

The views draw what they are given and report what the user did. They make no network calls; your app owns
the data, the requests and the navigation.

## Use

Add the package (a local path for now) and import `BurgersKit`. iOS 18 or newer; the buttons are plain
symbols with no glass background.

```swift
import BurgersKit
import SwiftUI

struct ChatScreen: View {
    @State private var draft = ""
    @State private var drawer = false
    let items: [ChatItem]
    let working: Bool

    var body: some View {
        DrawerContainer(isOpen: $drawer) {
            DrawerHeader(title: "my app") { EmptyView() }
        } content: {
            VStack(spacing: 0) {
                ChatHeader(title: "Chat", onMenu: { drawer = true })
                MessageList(items: items, working: working)
                Composer(text: $draft, placeholder: "Message", running: working, onSend: { /* send draft */ })
            }
        }
    }
}
```

| View | What it is |
| --- | --- |
| `DrawerContainer`, `DrawerHeader`, `DrawerSection`, `DrawerRow`, `DrawerFooter` | The drawer and its rows |
| `ChatHeader`, `GlassIcon`, `GlassIconButton` | A screen's top line, without a navigation bar |
| `MessageList`, `ChatItem`, `EmptyChat` | The transcript and the empty-chat greeting |
| `UserBubble`, `ReplyView`, `ThoughtRow`, `ToolRow`, `NoteRow`, `CodeBox` | One transcript row each |
| `MarkdownView`, `MarkdownDocumentModel` | Markdown (GFM tables, task lists) with highlighted code |
| `Composer`, `ChoiceChip`, `ChoiceOption`, `ChipTone` | The prompt card and its picks |
| `PermissionCard`, `PermissionPrompt`, `QueueStrip` | An agent asking first; prompts waiting for the turn |
| `StatusIcon`, `StatusDot`, `StatusTone`, `Banner`, `BrandMark` | Small status pieces |

## Theme

Every view reads a `KitTheme` from the environment. `KitTheme.burgers` (the default) is the web UI's
`burgers.css`; pass your own with `.kitTheme(_:)`.

## Tests

    xcodebuild test -scheme BurgersKit -destination 'platform=iOS Simulator,name=iPhone 16,OS=27.2' CODE_SIGNING_ALLOWED=NO

View snapshots (`ViewSnapshotTests`, [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing))
compare against `Tests/BurgersKitTests/__Snapshots__`, recorded on the iPhone 16 on iOS 27.2; another device or
OS fails them. A missing reference is recorded on the first run. After a deliberate look change, re-record with
`TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` (or `ios/scripts/sim snap --record`) and commit the images.

## License

MIT. Parts are adapted from claude-ios-ui (MIT); see `THIRD_PARTY_NOTICES.md`.
