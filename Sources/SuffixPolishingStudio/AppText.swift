import Foundation
import SuffixPolishingCore

enum AppText {
#if APP_LANG_EN
    static let appName = "File Suffix Helper"
    static let showWindow = "Show Window"
    static let quitApp = "Quit File Suffix Helper"
    static let headerTitle = "Batch Change or Add File Extensions"
    static let headerSubtitle = "Drop files, choose or enter a target extension, preview, then apply."
    static let dropTitle = "Drop Files"
    static let dropDetail = "Only explicit dropped regular files are processed"
    static let presetsTitle = "Quick Extensions"
    static let targetSuffix = "Target Extension"
    static let suffixPlaceholder = "jpg or .jpg"
    static let originalFileName = "Original Name"
    static let targetFileName = "Target Name"
    static let status = "Status"
    static let clear = "Clear"
    static let execute = "Rename"
    static let invalidSuffix = "Invalid extension"

    static func categoryTitle(_ category: SuffixPreset.Category) -> String {
        switch category {
        case .image:
            return "Images"
        case .document:
            return "Docs"
        case .archive:
            return "Archives"
        case .media:
            return "Media"
        }
    }

    static func statusTitle(_ status: RenameStatus) -> String {
        switch status {
        case .ready:
            return "Ready"
        case .conflict:
            return "Target exists, skipped"
        case .unsupported:
            return "Unsupported"
        case .invalidSuffix:
            return invalidSuffix
        case .success:
            return "Done"
        case let .failed(reason):
            return "Failed: \(reason)"
        }
    }
#else
    static let appName = "文件后缀助手"
    static let showWindow = "显示窗口"
    static let quitApp = "退出文件后缀助手"
    static let headerTitle = "批量更改或添加文件名后缀"
    static let headerSubtitle = "拖入文件，选择或输入目标后缀，确认预览后执行。"
    static let dropTitle = "拖入文件"
    static let dropDetail = "只处理明确拖入的普通文件"
    static let presetsTitle = "快捷后缀"
    static let targetSuffix = "目标后缀"
    static let suffixPlaceholder = "jpg 或 .jpg"
    static let originalFileName = "原文件名"
    static let targetFileName = "目标文件名"
    static let status = "状态"
    static let clear = "清空"
    static let execute = "执行改名"
    static let invalidSuffix = "无效后缀"

    static func categoryTitle(_ category: SuffixPreset.Category) -> String {
        switch category {
        case .image:
            return "图片"
        case .document:
            return "文档"
        case .archive:
            return "压缩包"
        case .media:
            return "音视频"
        }
    }

    static func statusTitle(_ status: RenameStatus) -> String {
        switch status {
        case .ready:
            return "待执行"
        case .conflict:
            return "目标已存在，跳过"
        case .unsupported:
            return "不支持"
        case let .invalidSuffix(reason):
            return reason
        case .success:
            return "已完成"
        case let .failed(reason):
            return "失败：\(reason)"
        }
    }
#endif
}
