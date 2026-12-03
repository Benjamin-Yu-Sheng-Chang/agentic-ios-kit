import CoreGraphics

/// Where a transcript keeps itself: at the end, with a prompt pinned at the top, or where the
/// user scrolled it. Every positioning it asks for snaps, except the jump to the end.
struct ListFollow: Equatable {
    enum Mode: Equatable { case end, pinned(Int), free }
    enum Move: Equatable { case none, end(animated: Bool), item(Int) }
    enum Phase { case idle, user, animating }

    private(set) var mode: Mode = .end
    private var phase = Phase.idle
    /// Within `endSlack` of the end: counts as at the end for the button and for leaving `free`.
    private var nearEnd = true
    /// Short of the very end: `end` has to snap down.
    private var shortOfEnd = false

    static let endSlack: CGFloat = 24

    var showsJump: Bool { mode != .end && !nearEnd }

    /// The list's current target, for the first content and a pass after it is laid out.
    var restore: Move {
        switch mode {
        case .end: .end(animated: false)
        case .pinned(let id): .item(id)
        case .free: .none
        }
    }

    mutating func open(pin: Int?) -> Move {
        mode = pin.map(Mode.pinned) ?? .end
        return restore
    }

    /// A new pin (this phone sent a prompt) moves to it; losing the pin only matters while pinned.
    mutating func pinChanged(_ pin: Int?) -> Move {
        if let pin { mode = .pinned(pin); return restore }
        guard case .pinned = mode else { return .none }
        mode = .end
        return restore
    }

    mutating func jumpToEnd() -> Move {
        mode = .end
        return .end(animated: true)
    }

    /// `distance`: from the bottom of the visible area to the end of the content.
    mutating func metrics(distanceToEnd distance: CGFloat) -> Move {
        nearEnd = distance < Self.endSlack
        shortOfEnd = distance > 1
        switch phase {
        case .user:
            if !nearEnd, mode == .end { mode = .free }
            if nearEnd, mode == .free { mode = .end }
            return .none
        case .animating:
            return .none
        case .idle:
            return settle()
        }
    }

    mutating func phaseChanged(_ next: Phase) -> Move {
        phase = next
        switch next {
        case .user:
            if case .pinned = mode { mode = nearEnd ? .end : .free }
            return .none
        case .animating:
            return .none
        case .idle:
            return settle()
        }
    }

    private mutating func settle() -> Move {
        switch mode {
        case .end: return shortOfEnd ? .end(animated: false) : .none
        case .pinned(let id): return .item(id)
        case .free:
            if nearEnd { mode = .end }
            return .none
        }
    }
}
