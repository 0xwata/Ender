import Foundation
import SwiftData

enum MediaType: String, Codable, CaseIterable {
    case photo = "photo"
    case video = "video"
    case voice = "voice"
    
    var displayName: String {
        switch self {
        case .photo: return "写真"
        case .video: return "動画"
        case .voice: return "音声"
        }
    }
}

@Model
final class Media {
    @Attribute(.unique) var id: String
    var type: MediaType
    var url: String
    var localPath: String?
    var order: Int
    var createdAt: Date
    
    // 動画・音声固有（nilで写真を表現）
    var duration: TimeInterval?
    
    // 動画固有
    var thumbnailUrl: String?
    
    // 写真固有
    var isMainPhoto: Bool = false
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.media) var profile: Profile?
    
    // TODO: Promptモデル完成後に有効化
    // @Relationship(deleteRule: .nullify, inverse: \Prompt.voiceMedia) var voicePrompt: Prompt?
    
    init(id: String = UUID().uuidString, type: MediaType, url: String, order: Int) {
        self.id = id
        self.type = type
        self.url = url
        self.order = order
        self.createdAt = Date()
    }
    
    // MARK: - Convenience Initializers
    
    /// 写真用の初期化
    static func photo(url: String, order: Int, isMain: Bool = false) -> Media {
        let media = Media(type: .photo, url: url, order: order)
        media.isMainPhoto = isMain
        return media
    }
    
    /// 動画用の初期化
    static func video(url: String, order: Int, duration: TimeInterval, thumbnailUrl: String? = nil) -> Media {
        let media = Media(type: .video, url: url, order: order)
        media.duration = duration
        media.thumbnailUrl = thumbnailUrl
        return media
    }
    
    /// 音声用の初期化
    static func voice(url: String, duration: TimeInterval, localPath: String? = nil) -> Media {
        let media = Media(type: .voice, url: url, order: 0)
        media.duration = duration
        media.localPath = localPath
        return media
    }
    
    // MARK: - Computed Properties
    
    /// ローカルファイルが存在するか
    var hasLocalFile: Bool {
        guard let localPath = localPath else { return false }
        return FileManager.default.fileExists(atPath: localPath)
    }
    
    /// ダウンロードが必要か
    var needsDownload: Bool {
        !hasLocalFile && !url.isEmpty
    }
    
    /// 表示用の時間文字列（動画・音声用）
    var formattedDuration: String? {
        guard let duration = duration else { return nil }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    /// ファイルサイズ（バイト）
    var fileSize: Int64? {
        guard hasLocalFile, let localPath = localPath else { return nil }
        
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: localPath)
            return attributes[.size] as? Int64
        } catch {
            return nil
        }
    }
    
    /// ファイルサイズの表示用文字列
    var formattedFileSize: String? {
        guard let size = fileSize else { return nil }
        
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }
    
    // MARK: - Methods
    
    /// メイン写真として設定
    func setAsMainPhoto() {
        guard type == .photo else { return }
        isMainPhoto = true
    }
    
    /// ローカルファイルパスを設定
    func setLocalPath(_ path: String) {
        localPath = path
    }
    
    /// サムネイルURLを設定（動画用）
    func setThumbnailUrl(_ url: String) {
        guard type == .video else { return }
        thumbnailUrl = url
    }
    
    /// メディアファイルを削除
    func deleteLocalFile() throws {
        guard let localPath = localPath else { return }
        
        if FileManager.default.fileExists(atPath: localPath) {
            try FileManager.default.removeItem(atPath: localPath)
            self.localPath = nil
        }
    }
}