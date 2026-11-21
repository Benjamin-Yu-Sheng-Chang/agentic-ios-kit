# Third-party notices

## claude-ios-ui

The layout of the chat screen, composer and drawer follows claude-ios-ui
(https://github.com/bryanrg22/claude-ios-ui). The Markdown model (`Markdown/MarkdownDocumentModel.swift`),
the table layout (`Markdown/MarkdownTableLayout.swift`), the code highlighter (`Markdown/CodeHighlighter.swift`),
parts of `Markdown/MarkdownView.swift` and the Markdown tests are adapted from it, under this license:

    MIT License
    
    Copyright (c) 2026 Bryan Ramirez-Gonzalez and contributors
    
    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:
    
    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.
    
    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

None of its fonts, logos or artwork are included. claude-ios-ui is not affiliated with Anthropic, and
neither is this kit.

## Dependencies

- swift-markdown (Apache License 2.0 with Runtime Library Exception) and swift-cmark (BSD-style):
  `Sources/BurgersKit/Resources/Swift-Markdown-LICENSE.txt` and `Swift-CMark-COPYING.txt`.
- HighlighterSwift (MIT) and the highlight.js it bundles (BSD 3-Clause):
  `Sources/BurgersKit/Resources/HighlighterSwift-LICENSE.txt` and `HighlightJS-LICENSE.txt`.

SwiftPM resolves their sources; none are copied into this package.
