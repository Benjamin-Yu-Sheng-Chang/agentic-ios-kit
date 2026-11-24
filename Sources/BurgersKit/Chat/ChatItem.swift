import Foundation

/// Rows come from your event stream; `MessageList` draws them.
public enum ChatItem: Identifiable, Hashable, Sendable {
    case user(id: Int, text: String)
    /// Markdown.
    case reply(id: Int, text: String)
    case thought(id: Int, text: String)
    /// `status` is free text; `StatusTone` maps the common ones to a look.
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

/// How a status string (a tool call's, an agent's, a task's) looks.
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
