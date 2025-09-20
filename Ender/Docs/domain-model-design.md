# HingeクローンPOC - ドメインモデル設計

## ER図（A案採用 - Media統合）

```mermaid
erDiagram
    User {
        string id PK
        string email
        string phoneNumber
        boolean isCurrentUser
        datetime createdAt
        datetime updatedAt
        datetime lastActiveAt
    }
    
    Profile {
        string id PK
        string firstName
        int age
        string bio
        string jobTitle
        string company
        string location
        boolean isProfileComplete
        int profileCompletionPercentage
        datetime createdAt
        datetime updatedAt
    }
    
    Media {
        string id PK
        string type
        string url
        string localPath
        int order
        float duration
        string thumbnailUrl
        boolean isMainPhoto
        datetime createdAt
    }
    
    Prompt {
        string id PK
        string question
        string textAnswer
        int order
        boolean hasTextAnswer
        boolean hasVoiceAnswer
        datetime createdAt
        datetime updatedAt
    }
    
    Like {
        string id PK
        string type
        string comment
        string promptId
        string mediaId
        datetime createdAt
    }
    
    Match {
        string id PK
        string status
        datetime matchedAt
        datetime lastMessageAt
        boolean isRead
        boolean conversationStarted
    }
    
    Message {
        string id PK
        string content
        string type
        string mediaUrl
        boolean isRead
        datetime createdAt
        datetime editedAt
    }
    
    UserPreferences {
        string id PK
        string gender
        string interestedInGenders
        int ageRangeMin
        int ageRangeMax
        int maxDistance
        string drinkingHabit
        boolean wantsKids
        boolean hasKids
        datetime updatedAt
    }
    
    Subscription {
        string id PK
        string tier
        boolean isActive
        datetime startDate
        datetime endDate
        boolean autoRenew
        int superLikesUsed
        int superLikesLimit
        datetime createdAt
        datetime updatedAt
    }

    %% Relationships
    User ||--o| Profile : has
    User ||--o| UserPreferences : has
    User ||--o| Subscription : has
    User ||--o{ Like : sends
    User ||--o{ Like : receives
    User ||--o{ Match : participates
    User ||--o{ Message : sends
    
    Profile ||--o{ Media : contains
    Profile ||--o{ Prompt : contains
    
    Prompt ||--o| Media : has_voice_answer
    
    Match ||--o{ Message : contains
```

## A案: Media統合モデル（採用版）

```swift
import Foundation
import SwiftData

// MARK: - Media Type Enum
enum MediaType: String, Codable, CaseIterable {
    case photo = "photo"
    case video = "video"
    case voice = "voice"
}

// MARK: - Media Model (統合版)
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
    @Relationship(deleteRule: .nullify, inverse: \Prompt.voiceMedia) var voicePrompt: Prompt?
    
    init(id: String = UUID().uuidString, type: MediaType, url: String, order: Int) {
        self.id = id
        self.type = type
        self.url = url
        self.order = order
        self.createdAt = Date()
    }
}

// MARK: - Updated Profile Model
@Model
final class Profile {
    @Attribute(.unique) var id: String
    var firstName: String
    var age: Int
    var bio: String?
    var jobTitle: String?
    var company: String?
    var education: String?
    var height: Int?
    var location: String?
    var latitude: Double?
    var longitude: Double?
    var isProfileComplete: Bool = false
    var profileCompletionPercentage: Int = 0
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \User.profile) var user: User?
    @Relationship(deleteRule: .cascade) var media: [Media] = []
    @Relationship(deleteRule: .cascade) var prompts: [Prompt] = []
    
    // Computed properties
    var photos: [Media] { media.filter { $0.type == .photo } }
    var videos: [Media] { media.filter { $0.type == .video } }
    var mainPhoto: Media? { photos.first { $0.isMainPhoto } }
    
    init(id: String = UUID().uuidString, firstName: String, age: Int) {
        self.id = id
        self.firstName = firstName
        self.age = age
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Updated Prompt Model  
@Model  
final class Prompt {
    @Attribute(.unique) var id: String
    var question: String
    var textAnswer: String?
    var order: Int
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.prompts) var profile: Profile?
    @Relationship(deleteRule: .cascade) var voiceMedia: Media? // voice type only
    
    // Computed properties
    var hasTextAnswer: Bool { textAnswer != nil && !textAnswer!.isEmpty }
    var hasVoiceAnswer: Bool { voiceMedia != nil }
    var isAnswered: Bool { hasTextAnswer || hasVoiceAnswer }
    
    init(id: String = UUID().uuidString, question: String, order: Int) {
        self.id = id
        self.question = question
        self.order = order
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
```

## A案のメリット・デメリット

### メリット：
- **シンプル**: 1つのMediaモデルで全て管理
- **開発速度**: POCに最適な実装速度
- **リレーション簡素**: Profile → Media のみ
- **クエリ簡単**: 1回のクエリで全メディア取得

### デメリット：
- **疎なデータ**: 各タイプに不要なプロパティ
- **型安全性**: プロパティの使用制限が必要
- **バリデーション**: タイプ別チェック処理が複雑

## C案: Protocol + 分離設計（参考版）

```swift
import Foundation
import SwiftData

// MARK: - Media Protocol
protocol MediaProtocol {
    var id: String { get }
    var url: String { get set }
    var localPath: String? { get set }
    var createdAt: Date { get }
}

// MARK: - Photo Model
@Model
final class Photo: MediaProtocol {
    @Attribute(.unique) var id: String
    var url: String
    var localPath: String?
    var order: Int
    var isMainPhoto: Bool = false
    var createdAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.photos) var profile: Profile?
    
    init(id: String = UUID().uuidString, url: String, order: Int) {
        self.id = id
        self.url = url
        self.order = order
        self.createdAt = Date()
    }
}

// MARK: - Video Model
@Model
final class Video: MediaProtocol {
    @Attribute(.unique) var id: String
    var url: String
    var localPath: String?
    var order: Int
    var duration: TimeInterval
    var thumbnailUrl: String?
    var createdAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.videos) var profile: Profile?
    
    init(id: String = UUID().uuidString, url: String, order: Int, duration: TimeInterval) {
        self.id = id
        self.url = url
        self.order = order
        self.duration = duration
        self.createdAt = Date()
    }
}

// MARK: - Voice Recording Model
@Model
final class VoiceRecording: MediaProtocol {
    @Attribute(.unique) var id: String
    var url: String
    var localPath: String?
    var duration: TimeInterval
    var createdAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Prompt.voiceAnswer) var prompt: Prompt?
    
    init(id: String = UUID().uuidString, url: String, duration: TimeInterval) {
        self.id = id
        self.url = url
        self.duration = duration
        self.createdAt = Date()
    }
}

// MARK: - Updated Profile Model
@Model
final class Profile {
    @Attribute(.unique) var id: String
    var firstName: String
    var age: Int
    var bio: String?
    var jobTitle: String?
    var company: String?
    var education: String?
    var height: Int?
    var location: String?
    var latitude: Double?
    var longitude: Double?
    var isProfileComplete: Bool = false
    var profileCompletionPercentage: Int = 0
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships - 分離されたメディア
    @Relationship(deleteRule: .nullify, inverse: \User.profile) var user: User?
    @Relationship(deleteRule: .cascade) var photos: [Photo] = []
    @Relationship(deleteRule: .cascade) var videos: [Video] = []
    @Relationship(deleteRule: .cascade) var prompts: [Prompt] = []
    
    // Computed property - 全メディア取得
    var allMedia: [any MediaProtocol] {
        var media: [any MediaProtocol] = []
        media.append(contentsOf: photos)
        media.append(contentsOf: videos)
        return media.sorted { $0.createdAt < $1.createdAt }
    }
    
    init(id: String = UUID().uuidString, firstName: String, age: Int) {
        self.id = id
        self.firstName = firstName
        self.age = age
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Updated Prompt Model
@Model  
final class Prompt {
    @Attribute(.unique) var id: String
    var question: String
    var textAnswer: String?
    var order: Int
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.prompts) var profile: Profile?
    @Relationship(deleteRule: .cascade) var voiceAnswer: VoiceRecording?
    
    // Computed properties
    var hasTextAnswer: Bool { textAnswer != nil && !textAnswer!.isEmpty }
    var hasVoiceAnswer: Bool { voiceAnswer != nil }
    var isAnswered: Bool { hasTextAnswer || hasVoiceAnswer }
    
    init(id: String = UUID().uuidString, question: String, order: Int) {
        self.id = id
        self.question = question
        self.order = order
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
```

## 共通メディア操作の例

```swift
// MediaProtocolを活用した共通処理
extension MediaProtocol {
    func delete() async throws {
        // ローカルファイル削除
        if let localPath = localPath {
            try FileManager.default.removeItem(atPath: localPath)
        }
        
        // リモートファイル削除API呼び出し
        try await MediaRepository.shared.deleteRemoteFile(url: url)
    }
    
    var isLocal: Bool {
        localPath != nil
    }
    
    var needsDownload: Bool {
        localPath == nil && !url.isEmpty
    }
}

// Repository での活用例
class MediaRepository {
    func uploadMedia<T: MediaProtocol>(_ media: T) async throws -> T {
        // 共通アップロード処理
        let uploadedUrl = try await uploadToServer(media.localPath!)
        media.url = uploadedUrl
        return media
    }
    
    func downloadMedia<T: MediaProtocol>(_ media: T) async throws {
        guard media.needsDownload else { return }
        
        let localPath = try await downloadFromServer(media.url)
        media.localPath = localPath
    }
}
```

## C案のメリット・デメリット

### メリット：
- **型安全**: 各メディアタイプ固有のプロパティ
- **共通処理**: Protocol で統一的な操作
- **拡張性**: 新しいメディアタイプ追加が容易
- **Swift らしい**: Protocol Oriented Programming

### デメリット：
- **複雑性**: 初期実装コスト高
- **クエリ複雑**: 全メディア取得時に複数クエリ
- **リレーション管理**: Profile → Photo, Video, VoiceRecording

## 実装推奨

**POC段階では複雑すぎるかもしれませんが**、将来の拡張性を考えると**C案が最も柔軟**です。

開発チームのスキルレベルと開発期間を考慮して選択してください：
- **短期POC**: A案（Media統合）
- **長期開発**: C案（Protocol + 分離）

どちらで進めますか？