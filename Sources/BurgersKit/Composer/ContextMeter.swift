import SwiftUI

/// How full an agent's context window is: a ring and a percentage in the composer bar (the web
/// UI's `ContextMeter`). Turns to warning past 80% and danger past 95%.
public struct ContextMeter: View {
    let used: Int64
    let size: Int64
    @Environment(\.kitTheme) private var theme

    public init(used: Int64, size: Int64) {
        self.used = used
        self.size = size
    }

    private var fraction: Double { size > 0 ? min(1, max(0, Double(used) / Double(size))) : 0 }

    private var ink: Color {
        fraction >= 0.95 ? theme.danger : fraction >= 0.8 ? theme.warning : theme.muted
    }

    public var body: some View {
        HStack(spacing: 5) {
            ZStack {
                Circle().stroke(theme.border, lineWidth: 2.5)
                Circle().trim(from: 0, to: fraction)
                    .stroke(ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 13, height: 13)
            Text("\(Int((fraction * 100).rounded()))%").monospacedDigit()
        }
        .font(.system(size: 12))
        .foregroundStyle(ink)
        .padding(.horizontal, 9).frame(height: 32)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Context \(Int((fraction * 100).rounded())) percent used, \(used) of \(size) tokens")
    }
}
