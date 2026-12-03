import Testing
@testable import BurgersKit

@Test func aChatOpensAtItsEndOrItsPinnedPromptWithoutAnimating() {
    var end = ListFollow()
    #expect(end.open(pin: nil) == .end(animated: false))
    var pinned = ListFollow()
    #expect(pinned.open(pin: 7) == .item(7))
}

@Test func contentThatArrivesWhileFollowingSnapsToTheEnd() {
    var f = ListFollow()
    _ = f.open(pin: nil)
    // A stale cached transcript replaced by a much longer one from the Mac: no animated scroll.
    #expect(f.metrics(distanceToEnd: 40_000) == .end(animated: false))
    #expect(!f.showsJump)
    #expect(f.metrics(distanceToEnd: 0) == .none)
}

@Test func scrollingAwayShowsTheButtonAndStopsFollowing() {
    var f = ListFollow()
    _ = f.open(pin: nil)
    #expect(f.phaseChanged(.user) == .none)
    #expect(f.metrics(distanceToEnd: 600) == .none)
    #expect(f.phaseChanged(.idle) == .none)
    #expect(f.showsJump)
    // New rows below do not pull the view down.
    #expect(f.metrics(distanceToEnd: 900) == .none)
    #expect(f.jumpToEnd() == .end(animated: true))
    #expect(!f.showsJump)
}

@Test func scrollingBackDownByHandFollowsAgain() {
    var f = ListFollow()
    _ = f.open(pin: nil)
    _ = f.phaseChanged(.user)
    _ = f.metrics(distanceToEnd: 600)
    _ = f.metrics(distanceToEnd: 10)
    #expect(f.phaseChanged(.idle) == .end(animated: false))
    #expect(!f.showsJump)
    #expect(f.metrics(distanceToEnd: 300) == .end(animated: false))
}

@Test func thePinnedPromptStaysAtTheTopAsItsReplyGrows() {
    var f = ListFollow()
    _ = f.open(pin: 3)
    #expect(f.metrics(distanceToEnd: 800) == .item(3))
    #expect(f.showsJump)
    #expect(f.metrics(distanceToEnd: 0) == .item(3))
    #expect(!f.showsJump)
}

@Test func theAnimatedJumpIsNotCutShortAndFinishesAtTheEnd() {
    var f = ListFollow()
    _ = f.open(pin: 3)
    _ = f.phaseChanged(.user)
    _ = f.metrics(distanceToEnd: 5_000)
    _ = f.phaseChanged(.idle)
    #expect(f.jumpToEnd() == .end(animated: true))
    _ = f.phaseChanged(.animating)
    #expect(f.metrics(distanceToEnd: 2_000) == .none)
    // Rows measured on the way down made the content taller than estimated.
    #expect(f.metrics(distanceToEnd: 120) == .none)
    #expect(f.phaseChanged(.idle) == .end(animated: false))
}

@Test func losingThePinOnlyMovesAPinnedList() {
    var pinned = ListFollow()
    _ = pinned.open(pin: 3)
    #expect(pinned.pinChanged(nil) == .end(animated: false))
    var reading = ListFollow()
    _ = reading.open(pin: 3)
    _ = reading.phaseChanged(.user)
    _ = reading.metrics(distanceToEnd: 2_000)
    _ = reading.phaseChanged(.idle)
    #expect(reading.pinChanged(nil) == .none)
    #expect(reading.pinChanged(9) == .item(9))
}
