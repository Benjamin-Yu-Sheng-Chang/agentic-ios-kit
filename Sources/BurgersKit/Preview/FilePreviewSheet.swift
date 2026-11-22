import PDFKit
import SwiftUI
import UIKit
import WebKit

/// What a previewed file holds, or why it is not shown.
public enum FileContent: Sendable {
    case loading
    case failed(String)
    case image(Data)
    /// An SVG document, drawn by the web engine (UIImage cannot).
    case svg(Data)
    case pdf(Data)
    case text(String, truncated: Bool)
    case unsupported
}

/// A workspace file in a sheet: a header with the type badge, name and folder, then the file.
public struct FilePreviewSheet: View {
    let path: String
    let content: FileContent
    let onClose: () -> Void
    @Environment(\.kitTheme) private var theme

    public init(path: String, content: FileContent, onClose: @escaping () -> Void) {
        self.path = path
        self.content = content
        self.onClose = onClose
    }

    private var name: String { (path as NSString).lastPathComponent }
    private var folder: String { (path as NSString).deletingLastPathComponent }
    private var badge: String {
        let ext = (name as NSString).pathExtension
        return ext.isEmpty ? "FILE" : String(ext.prefix(4)).uppercased()
    }

    public var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            file.frame(maxWidth: .infinity, maxHeight: .infinity).background(theme.codeBackground)
        }
        .background(theme.background)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text(badge)
                .font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(theme.muted)
                .frame(minWidth: 40).padding(.vertical, 6).padding(.horizontal, 6)
                .background(theme.codeBackground, in: .rect(cornerRadius: theme.smallRadius))
                .overlay { RoundedRectangle(cornerRadius: theme.smallRadius).stroke(theme.border, lineWidth: 0.6) }
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.system(size: 16, weight: .semibold)).foregroundStyle(theme.foreground).lineLimit(1)
                if !folder.isEmpty {
                    Text(folder).font(.system(size: 12, design: .monospaced)).foregroundStyle(theme.muted)
                        .lineLimit(1).truncationMode(.head)
                }
            }
            Spacer(minLength: 0)
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 13, weight: .semibold)).foregroundStyle(theme.muted)
                    .frame(width: 32, height: 32).background(theme.bubble, in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close preview")
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }

    @ViewBuilder private var file: some View {
        switch content {
        case .loading: ProgressView()
        case .failed(let message): Note(message)
        case .unsupported: Note("No preview for \(name).")
        case .image(let data):
            if let image = UIImage(data: data) {
                ZoomableCanvas { Image(uiImage: image).resizable().scaledToFit() }
            } else {
                Note("Unable to read \(name).")
            }
        case .svg(let data): ZoomableCanvas { SVGView(data: data) }
        case .pdf(let data): PDFPane(data: data)
        case .text(let text, let truncated):
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(text).font(.system(size: 12, design: .monospaced)).foregroundStyle(theme.foreground)
                        .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                    if truncated { Text("Showing the start of the file only.").font(.footnote).foregroundStyle(theme.subtle) }
                }
                .padding(16)
            }
        }
    }
}

private struct Note: View {
    let text: String
    @Environment(\.kitTheme) private var theme
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(.callout).foregroundStyle(theme.muted).multilineTextAlignment(.center).padding(24)
    }
}

/// A white card (images are often transparent or black on white) the content sits on.
private struct ZoomableCanvas<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @Environment(\.kitTheme) private var theme

    var body: some View {
        content()
            .padding(16)
            .background(Color.white, in: .rect(cornerRadius: theme.smallRadius))
            .overlay { RoundedRectangle(cornerRadius: theme.smallRadius).stroke(theme.border, lineWidth: 0.6) }
            .padding(16)
    }
}

private struct SVGView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        let svg = String(decoding: data, as: UTF8.self)
        let page = "<meta name=viewport content='width=device-width,initial-scale=1'><style>html,body{margin:0;height:100%;display:flex;align-items:center;justify-content:center}svg{max-width:100%;max-height:100%}</style>\(svg)"
        view.loadHTMLString(page, baseURL: nil)
    }
}

private struct PDFPane: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.document = PDFDocument(data: data)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}
