import Foundation

/// How long a book was open in front of the reader, and whether they moved in it. Time in the background doesn't count.
nonisolated struct ReadingVisit: Equatable, Sendable {
    let wasFinished: Bool
    var moved = false
    private var seconds: TimeInterval = 0
    private var activeSince: Date?

    init(wasFinished: Bool, now: Date = Date()) {
        self.wasFinished = wasFinished
        activeSince = now
    }

    mutating func pause(now: Date = Date()) {
        seconds = duration(now: now)
        activeSince = nil
    }

    mutating func resume(now: Date = Date()) {
        if activeSince == nil { activeSince = now }
    }

    func duration(now: Date = Date()) -> TimeInterval {
        seconds + (activeSince.map { max(0, now.timeIntervalSince($0)) } ?? 0)
    }
}

/// The app asks for a rating when somebody goes back to the library after really reading, never while it opens.
nonisolated enum ReviewPromptLogic {
    static let lastAskedKey = "reviewPromptLastAsked"

    static let minimumReading: TimeInterval = 3 * 60
    /// Apple shows its box at most three times a year, so asking more often would be wasted.
    static let pause: TimeInterval = 120 * 24 * 60 * 60

    static func shouldAsk(visit: ReadingVisit, isFinished: Bool, lastAsked: Date?, now: Date = Date()) -> Bool {
        if let lastAsked, now.timeIntervalSince(lastAsked) < pause { return false }
        if isFinished, !visit.wasFinished { return true }
        return visit.duration(now: now) >= minimumReading && visit.moved
    }
}
