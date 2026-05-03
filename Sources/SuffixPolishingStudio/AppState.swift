import Foundation
import SuffixPolishingCore

final class AppState {
    var onChange: (() -> Void)?

    private(set) var items: [RenameItem] = []
    private var trackedURLs: [UUID: URL] = [:]
    private var orderedIDs: [UUID] = []

    var rawSuffix: String = "jpg" {
        didSet {
            rebuildItems()
        }
    }

    var normalizedSuffixLabel: String {
        (try? SuffixRenamer.displaySuffix(rawSuffix)) ?? AppText.invalidSuffix
    }

    var canExecute: Bool {
        items.contains { $0.status.canExecute }
    }

    func addURLs(_ urls: [URL]) {
        for url in urls {
            guard !trackedURLs.values.contains(url) else {
                continue
            }

            let id = UUID()
            orderedIDs.append(id)
            trackedURLs[id] = url
        }

        rebuildItems()
    }

    func clear() {
        items.removeAll()
        trackedURLs.removeAll()
        orderedIDs.removeAll()
        onChange?()
    }

    func selectPreset(_ preset: SuffixPreset) {
        rawSuffix = preset.suffix
    }

    func execute() {
        let updatedItems = SuffixRenamer.executeItems(items)

        for item in updatedItems where item.status == .success {
            if let targetURL = item.targetURL {
                trackedURLs[item.id] = targetURL
            }
        }

        items = updatedItems
        onChange?()
    }

    private func rebuildItems() {
        items = orderedIDs.compactMap { id in
            guard let url = trackedURLs[id] else {
                return nil
            }

            var item = SuffixRenamer.plannedItem(for: url, suffix: rawSuffix)
            item = RenameItem(
                id: id,
                originalURL: item.originalURL,
                targetURL: item.targetURL,
                status: item.status
            )
            return item
        }
        onChange?()
    }
}
