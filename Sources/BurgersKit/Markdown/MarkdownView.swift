// Adapted from claude-ios-ui (MIT, Copyright (c) 2026 Bryan Ramirez-Gonzalez and contributors); see THIRD_PARTY_NOTICES.md.

import SwiftUI
import UIKit

/// Links open through the environment's `openURL`; `onAction` hears copies and images.
public struct MarkdownView: View {
    public let document: MarkdownDocumentModel
    private let onAction: (MarkdownAction) -> Void
    @State private var tableViewport: CGFloat = 0
    @Environment(\.kitTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    public init(document: MarkdownDocumentModel, onAction: @escaping (MarkdownAction) -> Void = { _ in }) {
        self.document = document
        self.onAction = onAction
    }

    public init(_ source: String, onAction: @escaping (MarkdownAction) -> Void = { _ in }) {
        self.init(document: .init(source: source), onAction: onAction)
    }

    private let headingSizes: [CGFloat] = [24, 21, 19, 17, 17, 17]

    public var body: some View {
        blocks(document.blocks)
            .foregroundStyle(theme.foreground)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { tableViewport = $0 }
            .environment(\.openURL, OpenURLAction { url in
                if let local = MarkdownAction.decodePresentationURL(url) {
                    if case .copyCode(let text) = local { UIPasteboard.general.string = text }
                    onAction(local)
                    return .handled
                }
                onAction(.openLink(url))
                return .systemAction
            })
    }

    private func blocks(_ blocks: [MarkdownBlock]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in render(block) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func inline(_ content: [MarkdownInline], font: Font? = nil, alignment: MarkdownColumnAlignment = .left) -> some View {
        Text(attributed(content, font: font ?? theme.bodyFont))
            .lineSpacing(4)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: alignment == .right ? .trailing : alignment == .center ? .center : .leading)
    }

    private func render(_ block: MarkdownBlock) -> AnyView {
        switch block {
        case .paragraph(let content):
            return AnyView(inline(content))
        case .heading(let level, let content):
            let size = headingSizes[min(max(level - 1, 0), headingSizes.count - 1)]
            return AnyView(inline(content, font: .system(size: size, weight: .semibold)).accessibilityAddTraits(.isHeader))
        case .rule:
            return AnyView(Rectangle().fill(theme.border).frame(height: 1))
        case .quote(let children):
            return AnyView(
                blocks(children).foregroundStyle(theme.muted).padding(.leading, 14)
                    .overlay(alignment: .leading) { Rectangle().fill(theme.borderStrong).frame(width: 3) })
        case .list(let start, let items):
            return AnyView(
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(item.checked.map { $0 ? "[x]" : "[ ]" } ?? start.map { "\($0 + index)." } ?? "\u{2022}")
                                .font(theme.bodyFont).foregroundStyle(theme.muted)
                                .frame(minWidth: 16, alignment: .trailing)
                            blocks(item.blocks)
                        }
                    }
                })
        case .code(let language, let content):
            return AnyView(codeBlock(language: language, content: content))
        case .table(let header, let rows, let alignments):
            return AnyView(table(header: header, rows: rows, alignments: alignments))
        case .unsupported(_, let source):
            return AnyView(Text(verbatim: source).font(theme.monoFont).textSelection(.enabled))
        }
    }

    private func codeBlock(language: String?, content: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(language ?? "").font(.system(size: 13, design: .monospaced))
                Spacer()
                Button {
                    UIPasteboard.general.string = content
                    onAction(.copyCode(content))
                } label: {
                    Image(systemName: "square.on.square").frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Copy code")
            }
            .foregroundStyle(theme.subtle).padding(.horizontal, 12).padding(.vertical, 4)
            Rectangle().fill(theme.border).frame(height: 0.5)
            ScrollView(.horizontal) {
                Text(highlighted(language: language, content: content))
                    .font(theme.monoFont).textSelection(.enabled).fixedSize(horizontal: true, vertical: false)
                    .padding(12)
            }
            .scrollIndicators(.hidden)
        }
        .background(theme.codeBackground, in: .rect(cornerRadius: theme.cardRadius))
        .overlay { RoundedRectangle(cornerRadius: theme.cardRadius).stroke(theme.border, lineWidth: 0.6) }
    }

    private func table(header: [[MarkdownInline]], rows: [[[MarkdownInline]]], alignments: [MarkdownColumnAlignment]) -> some View {
        let all = [header] + rows
        let columns = max(header.count, rows.map(\.count).max() ?? 0)
        return ScrollView(.horizontal) {
            MarkdownTableLayout(columns: columns, availableWidth: tableViewport, maximumColumnWidth: 174) {
                ForEach(all.indices, id: \.self) { row in
                    ForEach(0..<columns, id: \.self) { column in
                        let cell = column < all[row].count ? all[row][column] : []
                        inline(cell, font: row == 0 ? theme.bodyFont.bold() : theme.bodyFont,
                               alignment: column < alignments.count ? alignments[column] : .left)
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .background(row == 0 ? theme.codeBackground : .clear)
                            .overlay(alignment: .bottom) {
                                if row < all.count - 1 { Rectangle().fill(theme.border).frame(height: 0.5) }
                            }
                    }
                }
            }
            .clipShape(.rect(cornerRadius: theme.smallRadius))
            .overlay { RoundedRectangle(cornerRadius: theme.smallRadius).stroke(theme.border, lineWidth: 0.6) }
        }
    }

    private func highlighted(language: String?, content: String) -> AttributedString {
        let colored = CodeHighlighter.shared.highlight(content, language: language, theme: colorScheme == .dark ? .dark : .light)
        return (try? AttributedString(colored, including: \.uiKit)) ?? AttributedString(content)
    }

    /// A tiny tappable copy glyph after a path or link; tapping it copies `text`.
    private func copyGlyph(_ text: String) -> AttributedString {
        var glyph = AttributedString("\u{2009}\u{29C9}")
        glyph.font = .system(size: 11)
        glyph.foregroundColor = theme.subtle
        glyph.link = MarkdownAction.copyCode(text).presentationURL
        return glyph
    }

    private func attributed(_ children: [MarkdownInline], font: Font, bold: Bool = false, italic: Bool = false, strike: Bool = false,
                            copies: Bool = true) -> AttributedString {
        var result = AttributedString()
        for child in children {
            var run: AttributedString
            switch child {
            case .strong(let nested):
                run = attributed(nested, font: font, bold: true, italic: italic, strike: strike, copies: copies)
            case .emphasis(let nested):
                run = attributed(nested, font: font, bold: bold, italic: true, strike: strike, copies: copies)
            case .strikethrough(let nested):
                run = attributed(nested, font: font, bold: bold, italic: italic, strike: true, copies: copies)
            case .link(let destination, let nested):
                run = attributed(nested, font: font, bold: bold, italic: italic, strike: strike, copies: false)
                run.link = URL(string: destination)
                run.foregroundColor = theme.link
                if copies, let target = MarkdownCopy.linkTarget(destination) { run.append(copyGlyph(target)) }
            default:
                run = AttributedString(child.plainText)
                var face = font
                if case .code = child {
                    face = theme.monoFont
                    run.backgroundColor = theme.inlineCode
                }
                if bold { face = face.bold() }
                if italic { face = face.italic() }
                run.font = face
                run.strikethroughStyle = strike ? .single : nil
                if copies, case .code(let code) = child, MarkdownCopy.isCopyablePath(code) {
                    run.append(copyGlyph(code.trimmingCharacters(in: .whitespacesAndNewlines)))
                }
                if case .image(let image) = child {
                    run.link = MarkdownAction.image(image).presentationURL
                    run.foregroundColor = theme.link
                }
            }
            result.append(run)
        }
        return result
    }
}
