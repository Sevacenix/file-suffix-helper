import Foundation

public enum RenameStatus: Equatable {
    case ready
    case conflict
    case unsupported
    case invalidSuffix(String)
    case success
    case failed(String)

    public var title: String {
        switch self {
        case .ready:
            "待执行"
        case .conflict:
            "目标已存在，跳过"
        case .unsupported:
            "不支持"
        case let .invalidSuffix(reason):
            reason
        case .success:
            "已完成"
        case let .failed(reason):
            "失败：\(reason)"
        }
    }

    public var canExecute: Bool {
        self == .ready
    }
}

public struct RenameItem: Equatable {
    public let id: UUID
    public let originalURL: URL
    public var targetURL: URL?
    public var status: RenameStatus

    public var originalName: String {
        originalURL.lastPathComponent
    }

    public var targetName: String {
        targetURL?.lastPathComponent ?? "—"
    }

    public init(
        id: UUID = UUID(),
        originalURL: URL,
        targetURL: URL?,
        status: RenameStatus
    ) {
        self.id = id
        self.originalURL = originalURL
        self.targetURL = targetURL
        self.status = status
    }
}
