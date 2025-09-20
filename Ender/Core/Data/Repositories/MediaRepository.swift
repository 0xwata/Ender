import Foundation
import SwiftData

@MainActor
protocol MediaRepositoryProtocol: ObservableObject {
    func createMedia(type: MediaType, url: String, order: Int) async throws -> Media
    func updateMedia(_ media: Media) async throws
    func deleteMedia(_ media: Media) async throws
    func getMediaForProfile(_ profileId: String) -> [Media]
    func uploadMedia(_ media: Media, localPath: String) async throws -> String
}

@MainActor
final class MediaRepository: MediaRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext? = nil) {
        if let context = modelContext {
            self.modelContext = context
        } else {
            guard let context = DataManager.shared.getModelContext() else {
                fatalError("ModelContext is not available")
            }
            self.modelContext = context
        }
    }
    
    // MARK: - Media CRUD Operations
    
    /// メディアを作成
    func createMedia(type: MediaType, url: String, order: Int) async throws -> Media {
        let media = Media(type: type, url: url, order: order)
        
        modelContext.insert(media)
        
        do {
            try modelContext.save()
            print("✅ Media created: \(type.displayName)")
            return media
        } catch {
            print("❌ Error creating media: \(error)")
            throw RepositoryError.creationFailed(error.localizedDescription)
        }
    }
    
    /// メディア情報を更新
    func updateMedia(_ media: Media) async throws {
        do {
            try modelContext.save()
            print("✅ Media updated: \(media.type.displayName)")
        } catch {
            print("❌ Error updating media: \(error)")
            throw RepositoryError.updateFailed(error.localizedDescription)
        }
    }
    
    /// メディアを削除
    func deleteMedia(_ media: Media) async throws {
        // ローカルファイルも削除
        do {
            try media.deleteLocalFile()
        } catch {
            print("⚠️ Warning: Could not delete local file: \(error)")
        }
        
        modelContext.delete(media)
        
        do {
            try modelContext.save()
            print("✅ Media deleted: \(media.type.displayName)")
        } catch {
            print("❌ Error deleting media: \(error)")
            throw RepositoryError.deletionFailed(error.localizedDescription)
        }
    }
    
    // MARK: - Media Retrieval
    
    /// プロフィールのメディアを取得
    func getMediaForProfile(_ profileId: String) -> [Media] {
        let descriptor = FetchDescriptor<Media>(
            predicate: #Predicate<Media> { media in
                media.profile?.id == profileId
            },
            sortBy: [SortDescriptor(\.order)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching media for profile: \(error)")
            return []
        }
    }
    
    /// タイプ別メディア取得
    func getMediaByType(_ type: MediaType, for profileId: String) -> [Media] {
        let descriptor = FetchDescriptor<Media>(
            predicate: #Predicate<Media> { media in
                media.profile?.id == profileId
            },
            sortBy: [SortDescriptor(\.order)]
        )
        
        do {
            let allMedia = try modelContext.fetch(descriptor)
            return allMedia.filter { $0.type == type }
        } catch {
            print("❌ Error fetching media by type: \(error)")
            return []
        }
    }
    
    /// 写真のみ取得
    func getPhotos(for profileId: String) -> [Media] {
        return getMediaByType(.photo, for: profileId)
    }
    
    /// 動画のみ取得
    func getVideos(for profileId: String) -> [Media] {
        return getMediaByType(.video, for: profileId)
    }
    
    /// 音声のみ取得
    func getVoiceRecordings(for profileId: String) -> [Media] {
        return getMediaByType(.voice, for: profileId)
    }
    
    /// メイン写真を取得
    func getMainPhoto(for profileId: String) -> Media? {
        let descriptor = FetchDescriptor<Media>(
            predicate: #Predicate<Media> { media in
                media.profile?.id == profileId && 
                media.isMainPhoto == true
            }
        )
        
        do {
            let allMedia = try modelContext.fetch(descriptor)
            return allMedia.first { $0.type == .photo }
        } catch {
            print("❌ Error fetching main photo: \(error)")
            return nil
        }
    }
    
    // MARK: - Media Upload & Management
    
    /// メディアをアップロード（TODO: 実際のアップロード実装）
    func uploadMedia(_ media: Media, localPath: String) async throws -> String {
        // TODO: Supabase Storage または他のクラウドストレージへのアップロード
        // 現在はモック実装
        
        print("🔄 Uploading media: \(media.type.displayName)")
        
        // ローカルパスを設定
        media.setLocalPath(localPath)
        
        // 実際のアップロード処理をシミュレート
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1秒待機
        
        // モックURL生成
        let uploadedUrl = "https://storage.example.com/media/\(media.id).\(getFileExtension(for: media.type))"
        media.url = uploadedUrl
        
        try await updateMedia(media)
        
        print("✅ Media uploaded: \(uploadedUrl)")
        return uploadedUrl
    }
    
    /// ローカルファイルをダウンロード（TODO: 実際のダウンロード実装）
    func downloadMedia(_ media: Media) async throws -> String {
        guard media.needsDownload else {
            return media.localPath ?? ""
        }
        
        print("🔄 Downloading media: \(media.url)")
        
        // 実際のダウンロード処理をシミュレート
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5秒待機
        
        // モックローカルパス
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let localPath = documentsPath.appendingPathComponent("media/\(media.id).\(getFileExtension(for: media.type))").path
        
        media.setLocalPath(localPath)
        try await updateMedia(media)
        
        print("✅ Media downloaded: \(localPath)")
        return localPath
    }
    
    /// メディアの順序を更新
    func updateMediaOrder(for profileId: String, orderedMediaIds: [String]) async throws {
        let media = getMediaForProfile(profileId)
        
        for (index, mediaId) in orderedMediaIds.enumerated() {
            if let mediaItem = media.first(where: { $0.id == mediaId }) {
                mediaItem.order = index + 1
            }
        }
        
        do {
            try modelContext.save()
            print("✅ Media order updated for profile: \(profileId)")
        } catch {
            print("❌ Error updating media order: \(error)")
            throw RepositoryError.updateFailed(error.localizedDescription)
        }
    }
    
    /// メイン写真を設定
    func setMainPhoto(_ photo: Media, for profileId: String) async throws {
        guard photo.type == .photo else {
            throw RepositoryError.updateFailed("メイン写真には写真タイプのメディアのみ設定できます")
        }
        
        // 既存のメイン写真を解除
        let existingMainPhotos = getMediaByType(.photo, for: profileId).filter { $0.isMainPhoto }
        for existingPhoto in existingMainPhotos {
            existingPhoto.isMainPhoto = false
        }
        
        // 新しいメイン写真を設定
        photo.setAsMainPhoto()
        
        try await updateMedia(photo)
        print("✅ Main photo set for profile: \(profileId)")
    }
    
    // MARK: - Helper Methods
    
    private func getFileExtension(for type: MediaType) -> String {
        switch type {
        case .photo:
            return "jpg"
        case .video:
            return "mp4"
        case .voice:
            return "m4a"
        }
    }
    
    // MARK: - Statistics
    
    /// 総メディア数
    func getTotalMediaCount() -> Int {
        let descriptor = FetchDescriptor<Media>()
        
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            print("❌ Error counting media: \(error)")
            return 0
        }
    }
    
    /// タイプ別メディア数
    func getMediaCount(by type: MediaType) -> Int {
        let descriptor = FetchDescriptor<Media>()
        
        do {
            let allMedia = try modelContext.fetch(descriptor)
            return allMedia.filter { $0.type == type }.count
        } catch {
            print("❌ Error counting media by type: \(error)")
            return 0
        }
    }
    
    /// プロフィール別メディア統計
    func getMediaStatistics(for profileId: String) -> MediaStatistics {
        let allMedia = getMediaForProfile(profileId)
        
        let photos = allMedia.filter { $0.type == .photo }
        let videos = allMedia.filter { $0.type == .video }
        let voices = allMedia.filter { $0.type == .voice }
        
        return MediaStatistics(
            totalCount: allMedia.count,
            photoCount: photos.count,
            videoCount: videos.count,
            voiceCount: voices.count,
            hasMainPhoto: photos.contains { $0.isMainPhoto }
        )
    }
}

// MARK: - Supporting Types

struct MediaStatistics {
    let totalCount: Int
    let photoCount: Int
    let videoCount: Int
    let voiceCount: Int
    let hasMainPhoto: Bool
    
    var isMinimumRequirementMet: Bool {
        photoCount >= 3 && hasMainPhoto
    }
}