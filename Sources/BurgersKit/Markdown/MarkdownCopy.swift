import Foundation

/// The tiny copy glyph drawn after paths and links in message text.
enum MarkdownCopy {
    // A URL, an absolute, home or dot-relative path (spaces allowed after the first segment), or a bare
    // relative path with at least one slash and no spaces. Mirrors the web kit's `isCopyablePath`.
    private static let pathOrURL = try! NSRegularExpression(
        pattern: #"^(?:[a-z][a-z0-9+.-]*://\S+|~?/[^\s/].*|\.{1,2}/\S.*|[\w.@-]+(?:/[\w.@+-]+)+/?)$"#,
        options: [.caseInsensitive])

    /// Whether inline code reads as a path or URL a reader would want to copy.
    static func isCopyablePath(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return pathOrURL.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) != nil
    }

    /// What to copy for a link: its destination, unless it only jumps within the page.
    static func linkTarget(_ destination: String) -> String? {
        destination.isEmpty || destination.hasPrefix("#") ? nil : destination
    }
}
