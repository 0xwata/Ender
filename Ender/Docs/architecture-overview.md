# HingeクローンPOC - アーキテクチャ概要

## 中間テーブル設計

### 追加必要モデル

```swift
// MARK: - Block Relationship
@Model
final class BlockedUser {
    @Attribute(.unique) var id: String
    var blockedAt: Date
    var reason: String?
    
    // Relationships
    @Relationship(deleteRule: .nullify) var blocker: User? // ブロックした人
    @Relationship(deleteRule: .nullify) var blocked: User? // ブロックされた人
    
    init(id: String = UUID().uuidString, blocker: User, blocked: User) {
        self.id = id
        self.blockedAt = Date()
        self.blocker = blocker
        self.blocked = blocked
    }
}

// MARK: - Report System
@Model
final class ReportedUser {
    @Attribute(.unique) var id: String
    var reason: ReportReason
    var description: String?
    var reportedAt: Date
    var status: ReportStatus = .pending
    
    // Relationships
    @Relationship(deleteRule: .nullify) var reporter: User?
    @Relationship(deleteRule: .nullify) var reported: User?
    
    init(id: String = UUID().uuidString, reporter: User, reported: User, reason: ReportReason) {
        self.id = id
        self.reporter = reporter
        self.reported = reported
        self.reason = reason
        self.reportedAt = Date()
    }
}

enum ReportReason: String, Codable, CaseIterable {
    case inappropriate = "inappropriate"
    case spam = "spam"
    case fake = "fake"
    case harassment = "harassment"
    case other = "other"
}

enum ReportStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case reviewed = "reviewed"
    case resolved = "resolved"
}

// MARK: - User Activity Tracking
@Model
final class UserActivity {
    @Attribute(.unique) var id: String
    var activityType: ActivityType
    var targetUserId: String?
    var targetProfileId: String?
    var metadata: String? // JSON string for additional data
    var createdAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify) var user: User?
    
    init(id: String = UUID().uuidString, user: User, activityType: ActivityType) {
        self.id = id
        self.user = user
        self.activityType = activityType
        self.createdAt = Date()
    }
}

enum ActivityType: String, Codable, CaseIterable {
    case profileView = "profile_view"
    case profileLike = "profile_like"
    case messageView = "message_view"
    case appOpen = "app_open"
    case profileEdit = "profile_edit"
}
```

## 更新されたER図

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
    
    BlockedUser {
        string id PK
        datetime blockedAt
        string reason
    }
    
    ReportedUser {
        string id PK
        string reason
        string description
        datetime reportedAt
        string status
    }
    
    UserActivity {
        string id PK
        string activityType
        string targetUserId
        string targetProfileId
        string metadata
        datetime createdAt
    }

    %% Core Relationships
    User ||--o| Profile : has
    User ||--o| UserPreferences : has
    User ||--o| Subscription : has
    User ||--o{ Like : sends
    User ||--o{ Like : receives
    User ||--o{ Match : participates
    User ||--o{ Message : sends
    User ||--o{ UserActivity : performs
    
    Profile ||--o{ Media : contains
    Profile ||--o{ Prompt : contains
    
    Prompt ||--o| Media : has_voice_answer
    
    Match ||--o{ Message : contains
    
    %% Intermediate Tables
    User ||--o{ BlockedUser : blocks
    User ||--o{ BlockedUser : blocked_by
    User ||--o{ ReportedUser : reports
    User ||--o{ ReportedUser : reported_by
```

## ハイレベルアーキテクチャ

### システム全体構成

```mermaid
graph TB
    subgraph "Client Layer"
        iOS[iOS App - SwiftUI]
    end
    
    subgraph "Application Layer"
        App[EnderApp.swift<br/>App Configuration]
    end
    
    subgraph "Feature Layer"
        Auth[Authentication]
        Onboard[Onboarding]
        Profile[Profile Creation]
        Feed[Discovery Feed]
        Match[Matching Engine]
        Message[Messaging]
        Premium[Premium Features]
    end
    
    subgraph "Core Layer"
        Data[Data Models<br/>SwiftData]
        Repo[Repositories<br/>HTTP + Local]
        Utils[Utilities<br/>Location, Image, HTTP]
        Ext[Extensions]
    end
    
    subgraph "External Services"
        API[Backend API<br/>REST/GraphQL]
        Storage[Cloud Storage<br/>S3/CloudKit]
        Push[Push Notifications]
        Analytics[Analytics Service]
        Payment[In-App Purchase]
    end
    
    subgraph "Device Services"
        Camera[Camera/Photos]
        Location[Core Location]
        Contacts[Contacts Access]
        Notifications[Local Notifications]
    end

    %% Connections
    iOS --> App
    App --> Auth
    App --> Onboard
    App --> Profile
    App --> Feed
    App --> Match
    App --> Message
    App --> Premium
    
    Auth --> Data
    Onboard --> Data
    Profile --> Data
    Feed --> Data
    Match --> Data
    Message --> Data
    Premium --> Data
    
    Data --> Repo
    Repo --> Utils
    Repo --> API
    Repo --> Storage
    
    Auth --> Push
    Premium --> Payment
    Feed --> Analytics
    
    Profile --> Camera
    Auth --> Location
    Onboard --> Contacts
    Message --> Notifications
```

### データフロー

```mermaid
sequenceDiagram
    participant User
    participant UI
    participant ViewModel
    participant Repository
    participant SwiftData
    participant API
    participant CloudStorage

    %% Profile Creation Flow
    User->>UI: Upload Photo
    UI->>ViewModel: handlePhotoUpload()
    ViewModel->>Repository: uploadMedia(photo)
    Repository->>CloudStorage: Upload file
    CloudStorage-->>Repository: Return URL
    Repository->>SwiftData: Save Media model
    Repository->>API: Sync profile data
    Repository-->>ViewModel: Success
    ViewModel-->>UI: Update UI
    UI-->>User: Show success

    %% Matching Flow
    User->>UI: Swipe/Like Profile
    UI->>ViewModel: likeProfile(user)
    ViewModel->>Repository: sendLike(fromUser, toUser)
    Repository->>SwiftData: Save Like model
    Repository->>API: Send like to server
    API-->>Repository: Check for match
    alt Match Found
        Repository->>SwiftData: Create Match model
        Repository-->>ViewModel: Match created
        ViewModel-->>UI: Show match screen
    else No Match
        Repository-->>ViewModel: Like sent
        ViewModel-->>UI: Continue feed
    end
```

## テクニカルスタック

### フロントエンド
- **UI Framework**: SwiftUI
- **データバインディング**: `@Published`, `@StateObject`
- **ナビゲーション**: NavigationStack
- **画像処理**: PhotosUI, SwiftUI Image
- **位置情報**: CoreLocation

### データ層
- **ローカルDB**: SwiftData (iOS 17+)
- **HTTPクライアント**: URLSession
- **画像キャッシング**: URLSession + FileManager
- **設定管理**: UserDefaults + SwiftData

### 外部サービス連携
- **バックエンドAPI**: REST API (JSON)
- **ファイルストレージ**: AWS S3 / CloudKit
- **プッシュ通知**: Apple Push Notification Service
- **課金**: StoreKit 2
- **分析**: Apple Analytics / Firebase

### セキュリティ
- **認証**: JWT Token / OAuth2
- **データ暗号化**: HTTPS + SwiftData encryption
- **画像検証**: サーバーサイドでNSFW検出
- **プライバシー**: 位置情報の曖昧化

## 実装フェーズ

### Phase 1: 基盤構築 (1-2週間)
```mermaid
gantt
    title Phase 1: Foundation
    dateFormat  X
    axisFormat %s
    
    section Core Models
    User Model           :0, 2
    Profile Model        :0, 3
    Media Model          :1, 4
    
    section Repository Layer
    UserRepository       :2, 5
    ProfileRepository    :3, 6
    MediaRepository      :4, 7
    
    section Basic UI
    App Structure        :0, 3
    Navigation           :2, 5
    Common Components    :4, 7
```

### Phase 2: 認証・オンボーディング (1-2週間)
- Authentication Flow
- Onboarding Steps (22 screens)
- Profile Creation Basic

### Phase 3: コア機能 (2-3週間)
- Discovery Feed
- Profile Detail View
- Like/Match System
- Basic Messaging

### Phase 4: 高度機能 (必要に応じて)
- Premium Features
- Advanced Matching
- Push Notifications
- Analytics Integration

## パフォーマンス考慮事項

### データベース最適化
- SwiftData Indexing
- Lazy Loading for large datasets
- Batch operations for bulk updates

### メディア最適化
- Image resizing and compression
- Progressive image loading
- Video thumbnail generation
- CDN integration for media delivery

### ネットワーク最適化
- Request batching
- Response caching
- Background sync
- Offline-first architecture

この構成でスケーラブルなHingeクローンPOCが構築できます。