import SwiftUI

/// How a chat opens workspace files: which tool inputs and Markdown links name one, and what opening does.
public struct FileOpener {
    /// The file a tool call's input (JSON text) names, if it can be previewed.
    public var path: @Sendable (_ toolInput: String?) -> String?
    /// The file a Markdown link names, if it can be previewed.
    public var link: @Sendable (_ href: String) -> String?
    public var open: @MainActor (_ path: String) -> Void

    public init(path: @escaping @Sendable (String?) -> String?, link: @escaping @Sendable (String) -> String?,
                open: @escaping @MainActor (String) -> Void) {
        self.path = path
        self.link = link
        self.open = open
    }
}

extension EnvironmentValues {
    /// Set by a chat that can show its folder's files; tool rows and links read it.
    @Entry public var kitFileOpener: FileOpener? = nil
}
