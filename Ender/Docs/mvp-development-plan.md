# HingeクローンPOC - 1ヶ月MVP開発計画

## MVP仕様（最小限）

### 必須機能（1ヶ月以内）:
1. **ユーザー認証** - 電話番号認証のみ
2. **基本プロフィール作成** - 写真3枚 + 基本情報
3. **簡単フィード** - 他ユーザー一覧表示
4. **いいね機能** - Like/Pass
5. **基本マッチング** - 相互いいねでマッチ

### 削除機能（時間短縮）:
- オンボーディング22画面 → 3画面に削減
- プロンプト機能 → 後回し
- 音声機能 → 後回し  
- メッセージング → 後回し
- プレミアム機能 → 後回し

## データアーキテクチャ（MVP版）

### データの役割分担:
- **Supabase**: マスターデータ（全ユーザー情報、マッチ、いいね）
- **SwiftData**: ローカルキャッシュ（表示高速化、オフライン対応）

### Supabase テーブル設計

```sql
-- Users (認証 + 基本情報)
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Profiles (プロフィール情報)
CREATE TABLE profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    first_name VARCHAR(100) NOT NULL,
    age INTEGER NOT NULL,
    bio TEXT,
    location VARCHAR(255),
    is_complete BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Photos (写真)
CREATE TABLE photos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    order_index INTEGER NOT NULL,
    is_main BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Likes (いいね/パス)
CREATE TABLE likes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    from_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    to_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(10) NOT NULL CHECK (type IN ('like', 'pass')),
    created_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(from_user_id, to_user_id)
);

-- Matches (マッチ)
CREATE TABLE matches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user1_id UUID REFERENCES users(id) ON DELETE CASCADE,
    user2_id UUID REFERENCES users(id) ON DELETE CASCADE,
    matched_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user1_id, user2_id)
);
```

### SwiftData モデル（キャッシュ用）

```swift
// 最小限のローカルキャッシュモデル
@Model final class CachedProfile {
    @Attribute(.unique) var id: String
    var firstName: String
    var age: Int
    var bio: String?
    var mainPhotoUrl: String?
    var cachedAt: Date
    
    init(id: String, firstName: String, age: Int) {
        self.id = id
        self.firstName = firstName
        self.age = age
        self.cachedAt = Date()
    }
}

@Model final class CachedPhoto {
    @Attribute(.unique) var id: String
    var profileId: String
    var url: String
    var orderIndex: Int
    var isMain: Bool
    var cachedAt: Date
    
    init(id: String, profileId: String, url: String, orderIndex: Int) {
        self.id = id
        self.profileId = profileId
        self.url = url
        self.orderIndex = orderIndex
        self.isMain = false
        self.cachedAt = Date()
    }
}
```

## 1ヶ月開発スケジュール

### Week 1: インフラ・認証 (7日)
```mermaid
gantt
    title Week 1: Foundation
    dateFormat  YYYY-MM-DD
    section Setup
    Supabase Setup           :2024-01-01, 1d
    iOS Project Setup        :2024-01-01, 1d
    
    section Authentication
    Phone Auth UI            :2024-01-02, 2d
    Supabase Auth Integration:2024-01-03, 2d
    User Model & Repository  :2024-01-05, 2d
    
    section Testing
    Auth Flow Testing        :2024-01-07, 1d
```

**成果物:**
- Supabase プロジェクト設定完了
- 電話番号認証フロー動作
- User/Profile基本モデル

### Week 2: プロフィール作成 (7日)
```mermaid
gantt
    title Week 2: Profile Creation
    dateFormat  YYYY-MM-DD
    section UI Development
    Profile Creation UI      :2024-01-08, 3d
    Photo Upload UI          :2024-01-10, 2d
    
    section Backend
    Profile API Integration  :2024-01-08, 2d
    Photo Upload to Supabase :2024-01-11, 2d
    
    section Testing
    Profile Flow Testing     :2024-01-13, 1d
```

**成果物:**
- プロフィール作成フロー完成
- 写真アップロード機能
- Supabase Storage連携

### Week 3: フィード・いいね機能 (7日)
```mermaid
gantt
    title Week 3: Core Features
    dateFormat  YYYY-MM-DD
    section Feed Development
    User Feed UI             :2024-01-15, 3d
    Profile Card Component   :2024-01-16, 2d
    
    section Like System
    Like/Pass UI             :2024-01-18, 2d
    Like API & Matching Logic:2024-01-19, 2d
    
    section Testing
    Core Flow Testing        :2024-01-21, 1d
```

**成果物:**
- ユーザー発見フィード
- いいね/パス機能
- 基本マッチング機能

### Week 4: 統合・改善 (7日)
```mermaid
gantt
    title Week 4: Polish & Deploy
    dateFormat  YYYY-MM-DD
    section Integration
    End-to-End Testing       :2024-01-22, 2d
    Bug Fixes               :2024-01-23, 2d
    
    section Polish
    UI/UX Improvements      :2024-01-25, 2d
    Performance Optimization :2024-01-26, 1d
    
    section Deploy
    TestFlight Deployment   :2024-01-28, 1d
```

**成果物:**
- 動作するMVPアプリ
- TestFlight配信
- 基本的なユーザーテスト可能

## 技術選択（MVP最適化）

### 採用技術:
- **フロントエンド**: SwiftUI + NavigationStack
- **バックエンド**: Supabase (Database + Auth + Storage)
- **ローカルDB**: SwiftData (キャッシュのみ)
- **HTTPクライアント**: Supabase Swift SDK
- **写真処理**: PhotosUI (iOS標準)

### 除外技術（時間節約）:
- カスタムAPI開発
- 複雑な状態管理ライブラリ
- サードパーティUI
- 高度な画像処理

## リスク管理

### 高リスク要素:
1. **Supabase学習コスト** → 事前調査・チュートリアル完了
2. **写真アップロード複雑性** → シンプルな実装に絞る
3. **iOS審査** → TestFlightのみで本審査は後回し

### 時間バッファ:
- Week 4に2日間のバッファ確保
- 機能削減の優先度リスト準備

## 成功指標

### MVP完了条件:
- [ ] ユーザー登録・ログインができる
- [ ] プロフィール作成（写真3枚+基本情報）ができる
- [ ] 他ユーザーのプロフィールが見れる
- [ ] いいね/パスができる
- [ ] マッチが成立する
- [ ] TestFlightでテストユーザーが使える

### パフォーマンス目標:
- アプリ起動時間: 3秒以内
- フィード読み込み: 2秒以内
- 写真アップロード: 30秒以内

この計画で1ヶ月MVP開発が現実的に達成可能です。