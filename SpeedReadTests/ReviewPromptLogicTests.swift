import Foundation
import Testing
@testable import SpeedRead

@Suite("When the app asks for a rating")
struct ReviewPromptLogicTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func asks(after seconds: TimeInterval, moved: Bool = true, finished: Bool = false, lastAsked: Date? = nil) -> Bool {
        var visit = ReadingVisit(wasFinished: false, now: start)
        visit.moved = moved
        return ReviewPromptLogic.shouldAsk(visit: visit, isFinished: finished, lastAsked: lastAsked,
                                           now: start.addingTimeInterval(seconds))
    }

    @Test func asksAfterRealReadingOnly() {
        #expect(asks(after: 180))
        #expect(!asks(after: 179), "A short look isn't reading")
        #expect(!asks(after: 3_600, moved: false), "An open book nobody moved in isn't reading")
        #expect(asks(after: 20, finished: true), "Finishing a book is always a good moment")
    }

    @Test func waitsFourMonthsBetweenQuestions() {
        #expect(!asks(after: 600, lastAsked: start.addingTimeInterval(-119 * 86_400)))
        #expect(!asks(after: 20, finished: true, lastAsked: start.addingTimeInterval(-86_400)))
        #expect(asks(after: 600, lastAsked: start.addingTimeInterval(-121 * 86_400)))
    }

    @Test func timeInTheBackgroundDoesNotCount() {
        var visit = ReadingVisit(wasFinished: false, now: start)
        visit.pause(now: start.addingTimeInterval(60))
        visit.pause(now: start.addingTimeInterval(90))
        #expect(visit.duration(now: start.addingTimeInterval(9_000)) == 60)
        visit.resume(now: start.addingTimeInterval(10_000))
        #expect(visit.duration(now: start.addingTimeInterval(10_030)) == 90)
    }
}
