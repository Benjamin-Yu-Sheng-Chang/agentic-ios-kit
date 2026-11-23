import Foundation

/// The composer's queued-message editing (the web UI's `composer/useSendQueue.ts`), as pure rules:
/// clicking "edit" on a queued tab loads its text into the composer, saving any unsent draft;
/// clicking again restores the draft.
public struct QueueEditState: Equatable, Sendable {
    public var editingId: String?
    public var savedDraft: String

    public init(editingId: String? = nil, savedDraft: String = "") {
        self.editingId = editingId
        self.savedDraft = savedDraft
    }
}

/// Taps a queued item's text: loads it into the composer (saving the draft), or taps it again and
/// the item goes back to the queue with the draft restored.
public func toggleQueueEdit(_ state: QueueEditState, text: String, id: String, prompt: String) -> (state: QueueEditState, text: String) {
    if state.editingId == id {
        return (QueueEditState(), state.savedDraft)
    }
    let saved = state.editingId == nil ? text : state.savedDraft
    return (QueueEditState(editingId: id, savedDraft: saved), prompt)
}

/// The queue updated: the item being edited drained or was removed elsewhere, so restore the draft.
public func reconcileQueueEdit(_ state: QueueEditState, ids: [String]) -> (state: QueueEditState, restoredText: String?) {
    guard let editing = state.editingId, !ids.contains(editing) else { return (state, nil) }
    return (QueueEditState(), state.savedDraft)
}
