import Foundation

/// The model a session ran on, from its native record (the web UI's `composer/sessionModel.ts`).
/// A transcript names the concrete model id ("claude-opus-5-5", "qwen3.8-flash-next-iq4r-i8");
/// the menu offers short ids ("opus"), gateway ids and provider-prefixed ids. Continuing a
/// session starts it on the model it used, not on a cached pick.

private func isSep(_ c: Character) -> Bool { c == "-" || c == "_" || c == "." }

private func bare(_ id: String) -> Substring {
    id.lastIndex(of: "/").map { id[id.index(after: $0)...] } ?? Substring(id)
}

/// Compare shape: lowercase, no provider prefix, no separators.
private func norm(_ id: String) -> [Character] {
    Array(bare(id).lowercased().filter { !isSep($0) })
}

/// The offered id `model` is, or nil when no offer is that model: the offer's compare shape occurs
/// in the transcript's as whole segments (a provider prefix, a family prefix or a build suffix).
public func offeredModelOf(_ models: [String], _ model: String?) -> String? {
    guard let model, !model.isEmpty else { return nil }
    if models.contains(model) { return model }
    let t = norm(model)
    let raw = Array(bare(model))
    // Normalized index -> raw index, so segment boundaries are checked on the raw id.
    let pos = raw.indices.filter { !isSep(raw[$0]) }
    func startBoundary(_ i: Int) -> Bool {
        let r = i <= 0 ? 0 : pos[i]
        return r == 0 || isSep(raw[r - 1])
    }
    func endBoundary(_ i: Int) -> Bool {
        let r = i >= pos.count ? raw.count : pos[i - 1] + 1
        return r == raw.count || isSep(raw[r])
    }
    for id in models {
        let o = norm(id)
        if o == t { return id }
        guard !o.isEmpty, o.count <= t.count else { continue }
        for i in 0...(t.count - o.count) where Array(t[i..<(i + o.count)]) == o {
            if startBoundary(i) && endBoundary(i + o.count) { return id }
        }
    }
    return nil
}

/// The model a record last ran on: its last model turn that names one.
public func lastRecordModel(_ events: [(kind: String, model: String?)]) -> String? {
    events.last { $0.kind == "Model" && !($0.model ?? "").isEmpty }?.model
}
