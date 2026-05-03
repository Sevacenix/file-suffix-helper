import AppKit
import SuffixPolishingCore

final class MainWindowController: NSObject {
    private let appState = AppState()
    private let suffixField = NSTextField(string: "jpg")
    private let suffixPreviewLabel = NSTextField(labelWithString: ".jpg")
    private let tableView = NSTableView()
    private let executeButton = NSButton(title: AppText.execute, target: nil, action: nil)
    private let clearButton = NSButton(title: AppText.clear, target: nil, action: nil)
    let window: NSWindow

    override init() {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 820, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = AppText.appName
        window.minSize = NSSize(width: 720, height: 520)
        window.isReleasedWhenClosed = false
        window.center()

        self.window = window
        super.init()
        setupContent()
    }

    func showWindow() {
        window.center()
        window.makeKeyAndOrderFront(nil)
    }

    private func setupContent() {
        let contentView = window.contentView!

        let rootStack = NSStackView()
        rootStack.orientation = .vertical
        rootStack.alignment = .width
        rootStack.spacing = 18
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(rootStack)

        NSLayoutConstraint.activate([
            rootStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 22),
            rootStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -22),
            rootStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            rootStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])

        rootStack.addArrangedSubview(makeHeader())
        rootStack.addArrangedSubview(makeDropZone())
        rootStack.addArrangedSubview(makePresetSection())
        rootStack.addArrangedSubview(makeSuffixInputRow())
        rootStack.addArrangedSubview(makeTableSection())
        rootStack.addArrangedSubview(makeActionRow())

        appState.onChange = { [weak self] in
            self?.render()
        }

        render()
    }

    private func makeHeader() -> NSView {
        let title = NSTextField(labelWithString: AppText.headerTitle)
        title.font = .systemFont(ofSize: 22, weight: .bold)

        let subtitle = NSTextField(labelWithString: AppText.headerSubtitle)
        subtitle.font = .systemFont(ofSize: 13)
        subtitle.textColor = .secondaryLabelColor

        let stack = NSStackView(views: [title, subtitle])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 5
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }

    private func makeDropZone() -> NSView {
        let dropZone = DropZoneView()
        dropZone.translatesAutoresizingMaskIntoConstraints = false
        dropZone.onDropURLs = { [weak self] urls in
            self?.appState.addURLs(urls)
        }

        NSLayoutConstraint.activate([
            dropZone.heightAnchor.constraint(equalToConstant: 120)
        ])

        return dropZone
    }

    private func makePresetSection() -> NSView {
        let sectionStack = NSStackView()
        sectionStack.orientation = .vertical
        sectionStack.alignment = .leading
        sectionStack.spacing = 8
        sectionStack.translatesAutoresizingMaskIntoConstraints = false

        let title = NSTextField(labelWithString: AppText.presetsTitle)
        title.font = .systemFont(ofSize: 14, weight: .semibold)
        sectionStack.addArrangedSubview(title)

        for category in SuffixPreset.Category.allCases {
            sectionStack.addArrangedSubview(makePresetRow(for: category))
        }

        return sectionStack
    }

    private func makePresetRow(for category: SuffixPreset.Category) -> NSView {
        let label = NSTextField(labelWithString: AppText.categoryTitle(category))
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .secondaryLabelColor
        label.alignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false

        let buttonStack = NSStackView()
        buttonStack.orientation = .horizontal
        buttonStack.alignment = .centerY
        buttonStack.spacing = 7
        buttonStack.setHuggingPriority(.defaultLow, for: .horizontal)

        for preset in SuffixPreset.presets(in: category) {
            let button = PresetButton(preset: preset)
            button.target = self
            button.action = #selector(selectPreset(_:))
            button.bezelStyle = .rounded
            button.controlSize = .small
            button.font = .systemFont(ofSize: 12, weight: .medium)
            buttonStack.addArrangedSubview(button)
        }

        let row = NSStackView(views: [label, buttonStack])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            label.widthAnchor.constraint(equalToConstant: 70)
        ])

        return row
    }

    private func makeSuffixInputRow() -> NSView {
        let title = NSTextField(labelWithString: AppText.targetSuffix)
        title.font = .systemFont(ofSize: 14, weight: .semibold)

        suffixField.placeholderString = AppText.suffixPlaceholder
        suffixField.delegate = self
        suffixField.target = self
        suffixField.action = #selector(suffixFieldAction(_:))
        suffixField.translatesAutoresizingMaskIntoConstraints = false

        suffixPreviewLabel.font = .monospacedSystemFont(ofSize: 13, weight: .medium)
        suffixPreviewLabel.textColor = .secondaryLabelColor
        suffixPreviewLabel.alignment = .left
        suffixPreviewLabel.translatesAutoresizingMaskIntoConstraints = false

        let row = NSStackView(views: [title, suffixField, suffixPreviewLabel])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            title.widthAnchor.constraint(equalToConstant: 96),
            suffixField.widthAnchor.constraint(equalToConstant: 180),
            suffixPreviewLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 90)
        ])

        return row
    }

    private func makeTableSection() -> NSView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.borderType = .bezelBorder
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        tableView.headerView = NSTableHeaderView()
        tableView.usesAlternatingRowBackgroundColors = true
        tableView.rowHeight = 28
        tableView.delegate = self
        tableView.dataSource = self

        addColumn(identifier: "original", title: AppText.originalFileName, width: 270)
        addColumn(identifier: "target", title: AppText.targetFileName, width: 270)
        addColumn(identifier: "status", title: AppText.status, width: 180)

        scrollView.documentView = tableView

        NSLayoutConstraint.activate([
            scrollView.heightAnchor.constraint(greaterThanOrEqualToConstant: 190)
        ])

        return scrollView
    }

    private func makeActionRow() -> NSView {
        executeButton.target = self
        executeButton.action = #selector(executeRename)
        executeButton.bezelStyle = .rounded
        executeButton.keyEquivalent = "\r"

        clearButton.target = self
        clearButton.action = #selector(clearItems)
        clearButton.bezelStyle = .rounded

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let row = NSStackView(views: [spacer, clearButton, executeButton])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false
        return row
    }

    private func addColumn(identifier: String, title: String, width: CGFloat) {
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier(identifier))
        column.title = title
        column.width = width
        tableView.addTableColumn(column)
    }

    private func render() {
        suffixField.stringValue = appState.rawSuffix
        suffixPreviewLabel.stringValue = appState.normalizedSuffixLabel
        suffixPreviewLabel.textColor = appState.normalizedSuffixLabel == AppText.invalidSuffix
            ? .systemRed
            : .secondaryLabelColor
        executeButton.isEnabled = appState.canExecute
        clearButton.isEnabled = !appState.items.isEmpty
        tableView.reloadData()
    }

    @objc private func selectPreset(_ sender: PresetButton) {
        appState.selectPreset(sender.preset)
    }

    @objc private func suffixFieldAction(_ sender: NSTextField) {
        appState.rawSuffix = sender.stringValue
    }

    @objc private func executeRename() {
        appState.execute()
    }

    @objc private func clearItems() {
        appState.clear()
    }
}

extension MainWindowController: NSTextFieldDelegate {
    func controlTextDidChange(_ notification: Notification) {
        guard let textField = notification.object as? NSTextField, textField == suffixField else {
            return
        }

        appState.rawSuffix = textField.stringValue
    }
}

extension MainWindowController: NSTableViewDataSource, NSTableViewDelegate {
    func numberOfRows(in tableView: NSTableView) -> Int {
        appState.items.count
    }

    func tableView(
        _ tableView: NSTableView,
        viewFor tableColumn: NSTableColumn?,
        row: Int
    ) -> NSView? {
        guard row < appState.items.count,
              let columnIdentifier = tableColumn?.identifier.rawValue
        else {
            return nil
        }

        let item = appState.items[row]
        let text: String
        switch columnIdentifier {
        case "original":
            text = item.originalName
        case "target":
            text = item.targetName
        case "status":
            text = AppText.statusTitle(item.status)
        default:
            text = ""
        }

        let cell = NSTextField(labelWithString: text)
        cell.lineBreakMode = .byTruncatingMiddle
        cell.font = .systemFont(ofSize: 13)
        cell.textColor = color(for: item.status, columnIdentifier: columnIdentifier)
        return cell
    }

    private func color(for status: RenameStatus, columnIdentifier: String) -> NSColor {
        guard columnIdentifier == "status" else {
            return .labelColor
        }

        switch status {
        case .ready:
            return .secondaryLabelColor
        case .success:
            return .systemGreen
        case .conflict, .unsupported, .invalidSuffix, .failed:
            return .systemRed
        }
    }
}

final class PresetButton: NSButton {
    let preset: SuffixPreset

    init(preset: SuffixPreset) {
        self.preset = preset
        super.init(frame: .zero)
        title = preset.label
    }

    required init?(coder: NSCoder) {
        nil
    }
}
