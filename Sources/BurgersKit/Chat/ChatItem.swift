import Foundation

/// One row of a chat transcript. Build them from your own event stream; `MessageList` draws them.
public enum ChatItem: Identifiable, Hashable, Sendable {
    case user(id: Int, text: String)
    /// The agent's answer, Markdown.
    case reply(id: Int, text: String)
    case thought(id: Int, text: String)
    /// A tool call. `status` is free text; `ToolStatus` maps the common ones to a look.
    case tool(id: Int, callId: String, title: String, status: String, input: String?, output: String?)
    /// A line about the session itself (a turn ended, an error).
    case note(id: Int, text: String)

    public var id: Int {
        switch self {
        case .user(let id, _), .reply(let id, _), .thought(let id, _), .note(let id, _): id
        case .tool(let id, _, _, _, _, _): id
        }
    }
}

/// How a status string looks: a tool call's, an agent's or a task's.
public enum StatusTone: Sendable, Equatable {
    case working, done, failed, idle

    public init(_ status: String) {
        switch status {
        case "completed", "done", "ready", "online", "succeeded", "merged": self = .done
        case "failed", "error", "stopped", "cancelled": self = .failed
        case "pending", "in_progress", "running", "queued", "pushing", "merging", "prepared", "starting": self = .working
        default: self = .idle
        }
    }
}
