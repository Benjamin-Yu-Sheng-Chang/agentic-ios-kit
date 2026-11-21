import SwiftUI

/// The main screen over a drawer: opening it slides the screen right, rounds and dims it, and a
/// tap or a swipe left on the screen closes it. A swipe right from the left edge opens it.
public struct DrawerContainer<Drawer: View, Content: View>: View {
    @Binding var isOpen: Bool
    @ViewBuilder let drawer: () -> Drawer
    @ViewBuilder let content: () -> Content
    @GestureState private var drag: CGFloat = 0
    @Environment(\.kitTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(isOpen: Binding<Bool>, @ViewBuilder drawer: @escaping () -> Drawer, @ViewBuilder content: @escaping () -> Content) {
        _isOpen = isOpen
        self.drawer = drawer
        self.content = content
    }

    public var body: some View {
        GeometryReader { geo in
            let width = geo.size.width * 0.82
            let offset = min(width, max(0, (isOpen ? width : 0) + drag))
            ZStack(alignment: .leading) {
                theme.sidebar.ignoresSafeArea()
                drawer()
                    .frame(width: width)
                    .opacity(offset > 0 ? 1 : 0)
                content()
                    .frame(width: geo.size.width)
                    .background {
                        RoundedRectangle(cornerRadius: offset > 0 ? 36 : 0).fill(theme.background).ignoresSafeArea()
                    }
                    .overlay {
                        if offset > 0 {
                            Color.black.opacity(0.35 * offset / width).ignoresSafeArea()
                                .onTapGesture { set(false) }
                        }
                    }
                    .shadow(color: .black.opacity(offset > 0 ? 0.2 : 0), radius: 10)
                    .offset(x: offset)
                    .simultaneousGesture(swipe(width: width))
            }
        }
    }

    private func swipe(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 20)
            .updating($drag) { value, state, _ in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                if isOpen, value.translation.width < 0 { state = value.translation.width }
                if !isOpen, value.startLocation.x < 30, value.translation.width > 0 { state = value.translation.width }
            }
            .onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                if isOpen, value.translation.width < -width / 4 { set(false) }
                if !isOpen, value.startLocation.x < 30, value.translation.width > width / 4 { set(true) }
            }
    }

    private func set(_ open: Bool) {
        withAnimation(reduceMotion ? nil : .spring(response: 0.36, dampingFraction: 0.88)) { isOpen = open }
    }
}
