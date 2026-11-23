// The confirm a pick in a session's agent menu needs (the web UI's `switchWarning.ts`).

/// A harness and the model on it ("" for its default).
public struct MenuPick: Equatable, Sendable {
    public let harness: String
    public let model: String

    public init(harness: String, model: String) {
        self.harness = harness
        self.model = model
    }
}

/// Another harness cannot continue the session (`.harness`: the next send starts a new one);
/// another model on the session's harness loses its prompt cache (`.model`).
public enum SwitchWarning: String, Equatable, Sendable {
    case harness, model
}

/// The warning `picked` needs, given what the session is on and what is already picked. Picking the
/// session's own model, or again what is already picked, needs none.
public func switchWarning(_ picked: MenuPick, session: MenuPick, pending: MenuPick) -> SwitchWarning? {
    if picked.harness != session.harness { return picked.harness == pending.harness ? nil : .harness }
    if picked.model.isEmpty || session.model.isEmpty || picked.model == session.model { return nil }
    return pending.harness == session.harness && picked.model == pending.model ? nil : .model
}
