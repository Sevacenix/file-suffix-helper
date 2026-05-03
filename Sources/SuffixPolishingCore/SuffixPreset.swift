import Foundation

public struct SuffixPreset: Equatable {
    public enum Category: String, CaseIterable {
        case image
        case document
        case archive
        case media

        public var title: String {
            switch self {
            case .image:
                "图片"
            case .document:
                "文档"
            case .archive:
                "压缩包"
            case .media:
                "音视频"
            }
        }
    }

    public let category: Category
    public let label: String
    public let suffix: String

    public var id: String {
        "\(category.rawValue)-\(suffix)"
    }

    public init(category: Category, label: String, suffix: String) {
        self.category = category
        self.label = label
        self.suffix = suffix
    }

    public static let all: [SuffixPreset] = [
        SuffixPreset(category: Category.image, label: "JPG", suffix: "jpg"),
        SuffixPreset(category: Category.image, label: "JPEG", suffix: "jpeg"),
        SuffixPreset(category: Category.image, label: "PNG", suffix: "png"),
        SuffixPreset(category: Category.image, label: "WEBP", suffix: "webp"),
        SuffixPreset(category: Category.image, label: "GIF", suffix: "gif"),
        SuffixPreset(category: Category.image, label: "HEIC", suffix: "heic"),
        SuffixPreset(category: Category.image, label: "TIFF", suffix: "tiff"),
        SuffixPreset(category: Category.image, label: "BMP", suffix: "bmp"),
        SuffixPreset(category: Category.document, label: "PDF", suffix: "pdf"),
        SuffixPreset(category: Category.document, label: "TXT", suffix: "txt"),
        SuffixPreset(category: Category.document, label: "MD", suffix: "md"),
        SuffixPreset(category: Category.document, label: "DOCX", suffix: "docx"),
        SuffixPreset(category: Category.document, label: "XLSX", suffix: "xlsx"),
        SuffixPreset(category: Category.document, label: "PPTX", suffix: "pptx"),
        SuffixPreset(category: Category.document, label: "CSV", suffix: "csv"),
        SuffixPreset(category: Category.archive, label: "ZIP", suffix: "zip"),
        SuffixPreset(category: Category.archive, label: "RAR", suffix: "rar"),
        SuffixPreset(category: Category.archive, label: "7Z", suffix: "7z"),
        SuffixPreset(category: Category.archive, label: "TAR", suffix: "tar"),
        SuffixPreset(category: Category.archive, label: "GZ", suffix: "gz"),
        SuffixPreset(category: Category.media, label: "MP3", suffix: "mp3"),
        SuffixPreset(category: Category.media, label: "WAV", suffix: "wav"),
        SuffixPreset(category: Category.media, label: "MP4", suffix: "mp4"),
        SuffixPreset(category: Category.media, label: "MOV", suffix: "mov"),
        SuffixPreset(category: Category.media, label: "M4A", suffix: "m4a")
    ]

    public static func presets(in category: Category) -> [SuffixPreset] {
        all.filter { $0.category == category }
    }
}
