//  DocumentImporter.swift
import Foundation
import SwiftData

struct DocumentImporter {
    let modelContext: ModelContext

    func importFile(at url: URL) throws -> Book {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }

        let data = try Data(contentsOf: url)
        let fileName = url.lastPathComponent
        return try importBytes(data, filename: fileName)
    }

    /// Import already-in-memory bytes (e.g. from an OPDS download). No
    /// security-scoped resource handling; caller has already obtained the bytes.
    func importData(_ data: Data, filename: String, origin: BookOrigin? = nil) throws -> Book {
        try importBytes(data, filename: filename, origin: origin)
    }

    /// Import a book already on disk (an OPDS download). The bytes are mapped, not read into
    /// memory, so a large PDF is paged in by the extractor as it reads.
    func importDownloaded(at location: URL, filename: String, origin: BookOrigin? = nil) throws -> Book {
        let data = try Data(contentsOf: location, options: .mappedIfSafe)
        return try importBytes(data, filename: filename, origin: origin)
    }

    private func importBytes(_ data: Data, filename: String, origin: BookOrigin? = nil) throws -> Book {
        let fileExtension = (filename as NSString).pathExtension
        guard let format = SupportedFormat(fileExtension: fileExtension) else {
            throw ExtractionError.unsupportedFormat
        }
        // Over the bytes exactly as received: this is what a sync server registered when it
        // served them.
        let digest = KOReaderPartialMD5.digest(of: data)
        if let origin, let existing = try existingDownload(digest: digest, origin: origin) {
            return existing
        }

        let extractor: TextExtractor
        switch format {
        case .pdf:
            extractor = PDFExtractor()
        case .epub:
            extractor = EPUBExtractor()
        case .plainText:
            extractor = TextFileExtractor()
        case .richText:
            extractor = RTFExtractor()
        }

        let result = try extractor.extractText(from: data)
        let defaultTitle = (filename as NSString).deletingPathExtension
        let title = result.title ?? defaultTitle
        let author = result.author ?? "Unknown Author"

        let book = Book(
            title: title,
            author: author,
            extractedText: result.text,
            sourceFileName: filename,
            chapters: result.chapters
        )
        // Counted the way the reader counts, so whitespace or markers alone are no text either.
        // A scanned PDF used to land here as a 0-word book with nothing to say why.
        guard book.wordCount > 0 else {
            throw ExtractionError.noReadableText(format)
        }
        book.sourceDigest = digest
        book.origin = origin

        modelContext.insert(book)
        try modelContext.save()

        return book
    }

    private func existingDownload(digest: String, origin: BookOrigin) throws -> Book? {
        let targetDigest: String? = digest
        let descriptor = FetchDescriptor<Book>(
            predicate: #Predicate { $0.sourceDigest == targetDigest }
        )
        return try modelContext.fetch(descriptor).first { existing in
            existing.origin?.serverID == origin.serverID
                && existing.origin?.entryID == origin.entryID
        }
    }
}
