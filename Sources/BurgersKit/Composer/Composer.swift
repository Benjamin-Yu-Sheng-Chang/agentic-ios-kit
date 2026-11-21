import SwiftUI

/// The prompt card: the text on top, a row of chips under it, and one round button that sends,
/// or stops the running turn while the field is empty.
public struct Composer<Chips: View>: View {
    @Binding var text: String
    let placeholder: String
    /// The send button's fill (for example, the color of the agent the prompt goes to).
    let sendColor: Color?
    let running: Bool
    let sending: Bool
    let onSend: () -> Void
    let onStop: (() -> Void)?
    @ViewBuilder let chips: () -> Chips
    @FocusState private var focused: Bool
    @Environment(\.kitTheme) private var theme

    public init(text: Binding<String>, placeholder: String, sendColor: Color? = nil, running: Bool = false,
                sending: Bool = false, onSend: @escaping () -> Void, onStop: (() -> Void)? = nil,
                @ViewBuilder chips: @escaping () -> Chips) {
        _text = text
        self.placeholder = placeholder
        self.sendColor = sendColor
        self.running = running
        self.sending = sending
        self.onSend = onSend
        self.onStop = onStop
        self.chips = chips
    }

    private var empty: Bool { text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(theme.subtle), axis: .vertical)
                .font(theme.bodyFont)
                .foregroundStyle(theme.foreground)
                .lineLimit(1...10)
                .focused($focused)
                .tint(theme.accent)
                .padding(.horizontal, 6).padding(.top, 6)
            HStack(spacing: 6) {
                ScrollView(.horizontal) {
                    HStack(spacing: 6) { chips() }
                }
                .scrollIndicators(.hidden)
                .mask(HStack(spacing: 0) { Color.black; LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing).frame(width: 16) })
                Spacer(minLength: 0)
                actionButton
            }
        }
        .padding(8)
        .background(theme.surface, in: .rect(cornerRadius: theme.composerRadius))
        .overlay { RoundedRectangle(cornerRadius: theme.composerRadius).stroke(theme.borderStrong, lineWidth: 0.7) }
        .padding(.horizontal, focused ? 8 : 12)
        .padding(.bottom, 6)
        .animation(.snappy(duration: 0.2), value: focused)
    }

    @ViewBuilder private var actionButton: some View {
        if running, empty, let onStop {
            RoundButton(symbol: "stop.fill", label: "Stop", fill: theme.foreground, ink: theme.background, action: onStop)
        } else if sending {
            ProgressView().frame(width: 36, height: 36)
        } else {
            RoundButton(symbol: "arrow.up", label: "Send", fill: empty ? theme.bubble : (sendColor ?? theme.accent),
                        ink: empty ? theme.subtle : theme.accentForeground) {
                focused = false
                onSend()
            }
            .disabled(empty)
        }
    }
}

extension Composer where Chips == EmptyView {
    public init(text: Binding<String>, placeholder: String, sendColor: Color? = nil, running: Bool = false,
                sending: Bool = false, onSend: @escaping () -> Void, onStop: (() -> Void)? = nil) {
        self.init(text: text, placeholder: placeholder, sendColor: sendColor, running: running, sending: sending,
                  onSend: onSend, onStop: onStop) { EmptyView() }
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    let fill: Color
    let ink: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(ink)
                .frame(width: 36, height: 36).background(fill, in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
