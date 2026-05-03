import Foundation
import SuffixPolishingCore

enum SuffixRenamerTests {
    static let all: [(String, () throws -> Void)] = [
        ("replaces existing suffix", testReplacesExistingSuffix),
        ("adds suffix when missing", testAddsSuffixWhenMissing),
        ("treats leading-dot file as no suffix", testTreatsLeadingDotFileAsNoSuffix),
        ("replaces only last suffix segment", testReplacesOnlyLastSuffixSegment),
        ("normalizes preset-style suffix to lowercase", testNormalizesPresetStyleSuffixToLowercase),
        ("rejects empty suffix", testRejectsEmptySuffix),
        ("rejects path separators in suffix", testRejectsPathSeparatorsInSuffix),
        ("presets include common requested suffixes", testPresetsIncludeCommonRequestedSuffixes),
        ("planned item detects conflict", testPlannedItemDetectsConflict),
        ("execute renames file", testExecuteRenamesFile),
        ("execute does not overwrite conflict", testExecuteDoesNotOverwriteConflict),
        ("directory is unsupported", testDirectoryIsUnsupported)
    ]

    static func testReplacesExistingSuffix() throws {
        try expectEqual(
            SuffixRenamer.targetFileName(for: "a.txt", suffix: "md"),
            "a.md"
        )
    }

    static func testAddsSuffixWhenMissing() throws {
        try expectEqual(
            SuffixRenamer.targetFileName(for: "a", suffix: ".txt"),
            "a.txt"
        )
    }

    static func testTreatsLeadingDotFileAsNoSuffix() throws {
        try expectEqual(
            SuffixRenamer.targetFileName(for: ".env", suffix: "txt"),
            ".env.txt"
        )
    }

    static func testReplacesOnlyLastSuffixSegment() throws {
        try expectEqual(
            SuffixRenamer.targetFileName(for: "archive.tar.gz", suffix: "zip"),
            "archive.tar.zip"
        )
    }

    static func testNormalizesPresetStyleSuffixToLowercase() throws {
        try expectEqual(SuffixRenamer.displaySuffix("PNG"), ".png")
        try expectEqual(SuffixRenamer.displaySuffix(".PDF"), ".pdf")
    }

    static func testRejectsEmptySuffix() throws {
        try expectThrows(SuffixValidationError.empty) {
            _ = try SuffixRenamer.displaySuffix(".")
        }
    }

    static func testRejectsPathSeparatorsInSuffix() throws {
        try expectThrows(SuffixValidationError.containsPathSeparator) {
            _ = try SuffixRenamer.displaySuffix("folder/jpg")
        }
    }

    static func testPresetsIncludeCommonRequestedSuffixes() throws {
        let suffixes = Set(SuffixPreset.all.map(\.suffix))

        try expectTrue(suffixes.isSuperset(of: ["jpg", "png", "pdf", "zip", "rar"]))
    }

    static func testPlannedItemDetectsConflict() throws {
        let directory = try makeTemporaryDirectory()
        let sourceURL = directory.appendingPathComponent("sample.txt")
        let conflictURL = directory.appendingPathComponent("sample.png")
        try "source".write(to: sourceURL, atomically: true, encoding: .utf8)
        try "existing".write(to: conflictURL, atomically: true, encoding: .utf8)

        let item = SuffixRenamer.plannedItem(for: sourceURL, suffix: "png")

        try expectEqual(item.targetURL, conflictURL)
        try expectEqual(item.status, .conflict)
    }

    static func testExecuteRenamesFile() throws {
        let directory = try makeTemporaryDirectory()
        let sourceURL = directory.appendingPathComponent("sample.txt")
        let targetURL = directory.appendingPathComponent("sample.md")
        try "source".write(to: sourceURL, atomically: true, encoding: .utf8)

        let item = SuffixRenamer.plannedItem(for: sourceURL, suffix: "md")
        let result = SuffixRenamer.execute(item)

        try expectEqual(result.status, .success)
        try expectFalse(FileManager.default.fileExists(atPath: sourceURL.path))
        try expectTrue(FileManager.default.fileExists(atPath: targetURL.path))
    }

    static func testExecuteDoesNotOverwriteConflict() throws {
        let directory = try makeTemporaryDirectory()
        let sourceURL = directory.appendingPathComponent("sample.txt")
        let targetURL = directory.appendingPathComponent("sample.md")
        try "source".write(to: sourceURL, atomically: true, encoding: .utf8)
        try "existing".write(to: targetURL, atomically: true, encoding: .utf8)

        let item = RenameItem(originalURL: sourceURL, targetURL: targetURL, status: .ready)
        let result = SuffixRenamer.execute(item)

        try expectEqual(result.status, .conflict)
        try expectEqual(String(contentsOf: sourceURL, encoding: .utf8), "source")
        try expectEqual(String(contentsOf: targetURL, encoding: .utf8), "existing")
    }

    static func testDirectoryIsUnsupported() throws {
        let directory = try makeTemporaryDirectory()
        let item = SuffixRenamer.plannedItem(for: directory, suffix: "zip")

        try expectEqual(item.status, .unsupported)
        try expectNil(item.targetURL)
    }

    private static func makeTemporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("SuffixPolishingCoreTests")
            .appendingPathComponent(UUID().uuidString)

        try FileManager.default.createDirectory(
            at: url,
            withIntermediateDirectories: true
        )

        return url
    }
}

struct TestFailure: Error, CustomStringConvertible {
    let description: String
}

func expectEqual<T: Equatable>(_ actual: T, _ expected: T) throws {
    if actual != expected {
        throw TestFailure(description: "Expected \(expected), got \(actual)")
    }
}

func expectTrue(_ value: Bool) throws {
    if !value {
        throw TestFailure(description: "Expected true")
    }
}

func expectFalse(_ value: Bool) throws {
    if value {
        throw TestFailure(description: "Expected false")
    }
}

func expectNil<T>(_ value: T?) throws {
    if let value {
        throw TestFailure(description: "Expected nil, got \(value)")
    }
}

func expectThrows<T: Error & Equatable>(_ expectedError: T, _ body: () throws -> Void) throws {
    do {
        try body()
    } catch let error as T {
        try expectEqual(error, expectedError)
        return
    } catch {
        throw TestFailure(description: "Expected \(expectedError), got \(error)")
    }

    throw TestFailure(description: "Expected \(expectedError), but no error was thrown")
}
