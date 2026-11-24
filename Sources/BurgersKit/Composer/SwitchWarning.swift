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

/// `pending` is what is already picked: repeating it needs no warning.
public func switchWarning(_ picked: MenuPick, session: MenuPick, pending: MenuPick) -> SwitchWarning? {
    if picked.harness != session.harness { return picked.harness == pending.harness ? nil : .harness }
    if picked.model.isEmpty || session.model.isEmpty || picked.model == session.model { return nil }
    return pending.harness == session.harness && picked.model == pending.model ? nil : .model
}
