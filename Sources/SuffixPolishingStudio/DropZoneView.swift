import AppKit

final class DropZoneView: NSView {
    var onDropURLs: (([URL]) -> Void)?

    private let titleLabel = NSTextField(labelWithString: AppText.dropTitle)
    private let detailLabel = NSTextField(labelWithString: AppText.dropDetail)
    private var isHighlighted = false {
        didSet {
            needsDisplay = true
        }
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let bounds = bounds.insetBy(dx: 1, dy: 1)
        let path = NSBezierPath(roundedRect: bounds, xRadius: 8, yRadius: 8)
        let fillColor = isHighlighted
            ? NSColor.controlAccentColor.withAlphaComponent(0.14)
            : NSColor.windowBackgroundColor
        let strokeColor = isHighlighted
            ? NSColor.controlAccentColor
            : NSColor.separatorColor

        fillColor.setFill()
        path.fill()
        strokeColor.setStroke()
        path.lineWidth = isHighlighted ? 2 : 1
        path.stroke()
    }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        isHighlighted = canReadFileURLs(from: sender) 
        return isHighlighted ? .copy : []
    }

    override func draggingExited(_ sender: NSDraggingInfo?) {
        isHighlighted = false
    }

    override func draggingEnded(_ sender: NSDraggingInfo) {
        isHighlighted = false
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        defer {
            isHighlighted = false
        }

        let urls = readFileURLs(from: sender.draggingPasteboard)
        guard !urls.isEmpty else {
            return false
        }

        onDropURLs?(urls)
        return true
    }

    private func setup() {
        wantsLayer = true
        registerForDraggedTypes([.fileURL])

        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.alignment = .center

        detailLabel.font = .systemFont(ofSize: 13)
        detailLabel.textColor = .secondaryLabelColor
        detailLabel.alignment = .center

        let stack = NSStackView(views: [titleLabel, detailLabel])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            heightAnchor.constraint(greaterThanOrEqualToConstant: 116)
        ])
    }

    private func canReadFileURLs(from sender: NSDraggingInfo) -> Bool {
        !readFileURLs(from: sender.draggingPasteboard).isEmpty
    }

    private func readFileURLs(from pasteboard: NSPasteboard) -> [URL] {
        guard let objects = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) else {
            return []
        }

        return objects.compactMap { object in
            if let url = object as? URL {
                return url
            }
            return (object as? NSURL) as URL?
        }
    }
}
