// A session's record model as the menu's offered id, on the web UI's own fixture
// (webui/src/composer/sessionModel.test.ts).

import Testing
@testable import BurgersKit

private let offered = ["sonnet", "opus", "haiku", "qwen3.8-flash-next", "robertx/glm-5.3", "gpt-6.1-sol"]

@Test func transcriptModelIdMapsToTheOfferedIdOfTheSameModel() {
    #expect(offeredModelOf(offered, "claude-opus-5-5") == "opus")
    #expect(offeredModelOf(offered, "claude-sonnet-5-5") == "sonnet")
    #expect(offeredModelOf(offered, "qwen3.8-flash-next-iq4r-i8") == "qwen3.8-flash-next")
    #expect(offeredModelOf(offered, "gpt-6.1-sol") == "gpt-6.1-sol")
    #expect(offeredModelOf(["glm-5.3"], "robertx/glm-5.3") == "glm-5.3")
}

@Test func unknownOrPartialModelsGiveNil() {
    #expect(offeredModelOf(offered, "<synthetic>") == nil)
    #expect(offeredModelOf(offered, "gpt-5.6-sol") == nil)
    #expect(offeredModelOf(offered, "qwen3.7-plus") == nil)
    #expect(offeredModelOf([offered[3]], "qwen3.7-plus") == nil)
    #expect(offeredModelOf(offered, nil) == nil)
    #expect(offeredModelOf([], "opus") == nil)
}

@Test func theLastModelTurnIsTheSessionsModel() {
    let events: [(kind: String, model: String?)] = [
        ("Model", "claude-opus-5-5"), ("Tool", nil), ("Model", "qwen3.8-flash-next-iq4r-i8"), ("User", nil),
    ]
    #expect(offeredModelOf(offered, lastRecordModel(events)) == "qwen3.8-flash-next")
    #expect(lastRecordModel([]) == nil)
}
