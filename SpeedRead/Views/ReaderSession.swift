import Foundation
import Observation
import SwiftData

@MainActor
protocol ReadingPositionSaving {
    func save() throws
}

extension ModelContext: ReadingPositionSaving {}

@MainActor
protocol ReadingPositionSyncing {
    func syncReadingPosition(
        bookId: UUID,
        bookTitle: String,
        wordIndex: Int,
        timestamp: Date,
        furthestReadWordIndex: Int,
        didFinish: Bool,
        finishedAt: Date?
    )
    /// A browse move: the place changed without reading.
    func publishPlace(_ payload: WatchSyncLogic.PositionPayload)
    func beginLocalRun(
        bookId: UUID,
        snapshot: @escaping () -> WatchSyncLogic.PositionPayload?,
        onYield: @escaping (RemotePresence) -> Void
    )
    func endLocalRun(bookId: UUID)
}

/// Doubles that only care about reading commits need not model the live handoff.
extension ReadingPositionSyncing {
    func publishPlace(_ payload: WatchSyncLogic.PositionPayload) {}
    func beginLocalRun(
        bookId: UUID,
        snapshot: @escaping () -> WatchSyncLogic.PositionPayload?,
        onYield: @escaping (RemotePresence) -> Void
    ) {}
    func endLocalRun(bookId: UUID) {}
}

extension WatchSyncService: ReadingPositionSyncing {}

struct ReadingPositionCommit: Equatable {
    let index: Int
    let timestamp: Date
    let didSave: Bool
}

struct ReaderWordFlash: Equatable, Identifiable {
    let id: Int
    let wordIndex: Int
}

struct ReaderTapOutcome: Equatable {
    let commit: ReadingPositionCommit
    let flash: ReaderWordFlash
}

@MainActor
extension ReadingPositionCoordinator {

    static func commit(
        _ index: Int,
        wordCount: Int,
        book: Book,
        saver: any ReadingPositionSaving,
        sync: (any ReadingPositionSyncing)? = nil,
        serverSync: (any ServerPositionPushing)? = nil,
        now: Date = Date(),
        didFinish: Bool = false
    ) -> ReadingPositionCommit {
        let clamped = clampedIndex(index, wordCount: wordCount)
        book.ensurePositionMarkersInitialized()
        book.lastReadWordIndex = clamped
        book.lastReadDate = now
        book.finishedAt = completionDate(
            didFinish: didFinish, index: clamped, wordCount: wordCount,
            existingDate: book.finishedAt, now: now
        )
        book.browseWordIndex = clamped
        book.browseDate = now
        book.furthestReadWordIndex = max(book.furthestReadWordIndex, clamped)

        let didSave: Bool
        do {
            try saver.save()
            didSave = true
        } catch {
            didSave = false
        }

        let positionSync = sync ?? WatchSyncService.shared
        positionSync.syncReadingPosition(
            bookId: book.id,
            bookTitle: book.title,
            wordIndex: clamped,
            timestamp: now,
            furthestReadWordIndex: book.furthestReadWordIndex,
            didFinish: book.finishedAt != nil,
            finishedAt: book.finishedAt
        )
        (serverSync ?? ServerPositionSync.shared).noteCommitted(bookId: book.id)
        return ReadingPositionCommit(index: clamped, timestamp: now, didSave: didSave)
    }
}

@Observable
@MainActor
final class ReaderSession {
    private(set) var cachedWords: [String] = []
    private(set) var paragraphs: [ReaderParagraph] = []
    private(set) var pendingScrollIndex: Int?
    private(set) var wordFlash: ReaderWordFlash?

    /// The word at the middle of the screen, and whether the reader's own finger brought it there.
    @ObservationIgnored private(set) var wordInView: Int?
    @ObservationIgnored private var scrolledByReader = false

    private var nextFlashID = 0
    private var hasLoaded = false

    func load(book: Book) {
        guard !hasLoaded else { return }
        hasLoaded = true
        book.ensureTokensCached()
        book.ensurePositionMarkersInitialized()
        cachedWords = book.words
        paragraphs = ReaderParagraphizer.paragraphs(
            from: book.extractedText,
            allWords: cachedWords
        )
    }

    func clampedIndex(_ index: Int) -> Int {
        ReadingPositionCoordinator.clampedIndex(index, wordCount: cachedWords.count)
    }

    func paragraphAnchorID(for index: Int) -> Int? {
        let target = clampedIndex(index)
        return paragraphs.last { $0.startIndex <= target }?.id
    }

    func isParagraphInView(_ id: Int) -> Bool {
        wordInView.map { paragraphAnchorID(for: $0) == id } ?? false
    }

    /// Close enough to glide there instead of jumping.
    func isNearView(_ index: Int) -> Bool {
        wordInView.map { abs($0 - index) < 300 } ?? false
    }

    func scrollAnchorID(for index: Int) -> String {
        "word-\(index)"
    }

    func commitReadingPosition(
        _ index: Int,
        book: Book,
        saver: any ReadingPositionSaving,
        sync: (any ReadingPositionSyncing)? = nil,
        now: Date = Date()
    ) -> ReadingPositionCommit {
        ReadingPositionCoordinator.commit(
            index,
            wordCount: cachedWords.count,
            book: book,
            saver: saver,
            sync: sync,
            now: now
        )
    }

    func handleWordTap(
        at index: Int,
        book: Book,
        saver: any ReadingPositionSaving,
        sync: (any ReadingPositionSyncing)? = nil,
        now: Date = Date()
    ) -> ReaderTapOutcome {
        let commit = commitReadingPosition(
            index,
            book: book,
            saver: saver,
            sync: sync,
            now: now
        )
        nextFlashID += 1
        let flash = ReaderWordFlash(id: nextFlashID, wordIndex: commit.index)
        wordFlash = flash
        return ReaderTapOutcome(commit: commit, flash: flash)
    }

    func clearWordFlash(_ flash: ReaderWordFlash) {
        guard wordFlash == flash else { return }
        wordFlash = nil
    }

    /// A chapter, bookmark or highlight jump moves the place, and the watch with it.
    @discardableResult
    func browse(
        to index: Int,
        book: Book,
        saver: any ReadingPositionSaving,
        sync: (any ReadingPositionSyncing)? = nil,
        now: Date = Date()
    ) -> Bool {
        book.ensurePositionMarkersInitialized()
        let target = clampedIndex(index)
        scroll(to: target)
        guard target != book.browseWordIndex else { return true }
        book.browseWordIndex = target
        book.browseDate = now
        (sync ?? WatchSyncService.shared).publishPlace(book.positionPayload())
        do {
            try saver.save()
            return true
        } catch {
            return false
        }
    }

    /// The reader opens on the place, which may have moved on the watch.
    func requestInitialScroll(for book: Book) {
        book.ensurePositionMarkersInitialized()
        scroll(to: clampedIndex(book.browseWordIndex))
    }

    /// Opening a book: the page the reader had scrolled to, unless the place moved after that.
    func openPage(of book: Book) {
        guard let page = book.pageWordIndex, let left = book.pageDate,
              left > (book.browseDate ?? .distantPast) else { return requestInitialScroll(for: book) }
        book.ensurePositionMarkersInitialized()
        scroll(to: clampedIndex(page))
    }

    func reconcileRSVPDismiss(for book: Book) {
        scroll(to: clampedIndex(book.browseWordIndex))
    }

    private func scroll(to index: Int) {
        pendingScrollIndex = index
        scrolledByReader = false
    }

    func noteWordInView(_ index: Int) {
        wordInView = index
    }

    func noteReaderScroll() {
        // A finger on the page ends the app's own scrolling.
        pendingScrollIndex = nil
        scrolledByReader = true
    }

    /// Leaving the book or the app. A page only the app itself scrolled to is not worth keeping.
    func keepPage(of book: Book, now: Date = Date()) {
        guard scrolledByReader, let wordInView else { return }
        book.pageWordIndex = clampedIndex(wordInView)
        book.pageDate = now
    }

    func consumePendingScroll() -> Int? {
        defer { pendingScrollIndex = nil }
        return pendingScrollIndex
    }

    func cycleTheme(from rawValue: String) -> String {
        let current = ReaderThemeMode(rawValue: rawValue) ?? .parchment
        switch current {
        case .parchment:
            return ReaderThemeMode.sepia.rawValue
        case .sepia:
            return ReaderThemeMode.night.rawValue
        case .night:
            return ReaderThemeMode.parchment.rawValue
        }
    }
}
