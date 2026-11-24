import Foundation

/// The composer's queued-message editing, as pure rules (the web UI's `composer/useSendQueue.ts`).
public struct QueueEditState: Equatable, Sendable {
    public var editingId: String?
    public var savedDraft: String

    public init(editingId: String? = nil, savedDraft: String = "") {
        self.editingId = editingId
        self.savedDraft = savedDraft
    }
}

public func toggleQueueEdit(_ state: QueueEditState, text: String, id: String, prompt: String) -> (state: QueueEditState, text: String) {
    if state.editingId == id {
        return (QueueEditState(), state.savedDraft)
    }
    let saved = state.editingId == nil ? text : state.savedDraft
    return (QueueEditState(editingId: id, savedDraft: saved), prompt)
}

/// The queue updated: restores the draft when the edited item drained or was removed elsewhere.
public func reconcileQueueEdit(_ state: QueueEditState, ids: [String]) -> (state: QueueEditState, restoredText: String?) {
    guard let editing = state.editingId, !ids.contains(editing) else { return (state, nil) }
    return (QueueEditState(), state.savedDraft)
}
