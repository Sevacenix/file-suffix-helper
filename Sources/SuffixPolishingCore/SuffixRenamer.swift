import Foundation

public enum SuffixValidationError: Error, Equatable {
    case empty
    case containsPathSeparator

    public var message: String {
        switch self {
        case .empty:
            "请输入后缀"
        case .containsPathSeparator:
            "后缀不能包含路径分隔符"
        }
    }
}

public enum SuffixRenamer {
    public static func normalizedSuffix(_ rawValue: String) throws -> String {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let nsValue = trimmed as NSString
        var startIndex = 0

        while startIndex < nsValue.length,
              nsValue.character(at: startIndex) == CharacterCode.period {
            startIndex += 1
        }

        let suffix = nsValue.substring(from: startIndex).lowercased()

        guard !suffix.isEmpty else {
            throw SuffixValidationError.empty
        }

        guard !suffix.contains("/") && !suffix.contains("\\") else {
            throw SuffixValidationError.containsPathSeparator
        }

        return suffix
    }

    public static func displaySuffix(_ rawValue: String) throws -> String {
        ".\(try normalizedSuffix(rawValue))"
    }

    public static func targetFileName(for fileName: String, suffix rawSuffix: String) throws -> String {
        let suffix = try normalizedSuffix(rawSuffix)
        let baseName = baseNameByReplacingLastSuffix(in: fileName)
        return "\(baseName).\(suffix)"
    }

    public static func plannedItem(
        for url: URL,
        suffix rawSuffix: String,
        fileManager: FileManager = .default
    ) -> RenameItem {
        guard isSupportedPlainFile(url, fileManager: fileManager) else {
            return RenameItem(originalURL: url, targetURL: nil, status: .unsupported)
        }

        do {
            let targetName = try targetFileName(for: url.lastPathComponent, suffix: rawSuffix)
            let targetURL = url.deletingLastPathComponent().appendingPathComponent(targetName)

            if targetURL == url {
                return RenameItem(originalURL: url, targetURL: targetURL, status: .ready)
            }

            if fileManager.fileExists(atPath: targetURL.path) {
                return RenameItem(originalURL: url, targetURL: targetURL, status: .conflict)
            }

            return RenameItem(originalURL: url, targetURL: targetURL, status: .ready)
        } catch {
            return RenameItem(
                originalURL: url,
                targetURL: nil,
                status: .invalidSuffix(errorMessage(from: error))
            )
        }
    }

    public static func plannedItems(
        for urls: [URL],
        suffix rawSuffix: String,
        fileManager: FileManager = .default
    ) -> [RenameItem] {
        var items: [RenameItem] = []

        for url in urls {
            items.append(plannedItem(for: url, suffix: rawSuffix, fileManager: fileManager))
        }

        return items
    }

    public static func execute(_ item: RenameItem, fileManager: FileManager = .default) -> RenameItem {
        guard item.status.canExecute, let targetURL = item.targetURL else {
            return item
        }

        if targetURL.path == item.originalURL.path {
            var updated = item
            updated.status = .success
            return updated
        }

        if fileManager.fileExists(atPath: targetURL.path), targetURL != item.originalURL {
            var updated = item
            updated.status = .conflict
            return updated
        }

        do {
            try fileManager.moveItem(at: item.originalURL, to: targetURL)
            var updated = item
            updated.status = .success
            return updated
        } catch {
            var updated = item
            updated.status = .failed(error.localizedDescription)
            return updated
        }
    }

    public static func executeItems(_ items: [RenameItem], fileManager: FileManager = .default) -> [RenameItem] {
        var updatedItems: [RenameItem] = []

        for item in items {
            updatedItems.append(execute(item, fileManager: fileManager))
        }

        return updatedItems
    }

    private static func baseNameByReplacingLastSuffix(in fileName: String) -> String {
        let nsName = fileName as NSString
        let range = nsName.range(of: ".", options: .backwards)

        guard range.location != NSNotFound, range.location != 0 else {
            return fileName
        }

        return nsName.substring(to: range.location)
    }

    private static func isSupportedPlainFile(_ url: URL, fileManager: FileManager) -> Bool {
        var isDirectory = ObjCBool(false)
        guard fileManager.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else {
            return false
        }

        if (try? fileManager.destinationOfSymbolicLink(atPath: url.path)) != nil {
            return false
        }

        guard let attributes = try? fileManager.attributesOfItem(atPath: url.path),
              let fileType = attributes[FileAttributeKey.type] as? FileAttributeType
        else {
            return true
        }

        return fileType == FileAttributeType.typeRegular
    }

    private static func errorMessage(from error: Error) -> String {
        if let validationError = error as? SuffixValidationError {
            return validationError.message
        }

        return String(describing: error)
    }
}

private enum CharacterCode {
    static let period: unichar = 46
}
