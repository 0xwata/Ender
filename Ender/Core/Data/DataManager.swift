import Foundation
import SwiftData

@MainActor
final class DataManager {
    static let shared = DataManager()
    
    private(set) var modelContainer: ModelContainer?
    private(set) var modelContext: ModelContext?
    
    private init() {}
    
    /// SwiftDataのセットアップ
    func setup() throws {
        print("🔧 Creating SwiftData schema...")
        
        let schema = Schema([
            // 既存モデル（削除予定）
            Item.self,
            
            // コアモデル
            User.self,
            Profile.self,
            Media.self,
            Prompt.self,
            
            // 新しく追加されたモデル
            Like.self,
            Match.self,
            Message.self,
            UserPreferences.self,
            Subscription.self,
        ])
        
        print("📦 Schema entities: \(schema.entities.map { $0.name })")
        
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false // 永続化を有効
        )
        
        print("🏗️ Creating ModelContainer...")
        
        do {
            modelContainer = try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
            print("✅ ModelContainer created successfully")
        } catch {
            print("❌ ModelContainer creation failed: \(error)")
            throw error
        }
        
        guard let container = modelContainer else {
            print("❌ ModelContainer is unexpectedly nil")
            throw DataManagerError.containerCreationFailed
        }
        
        print("🔧 Creating ModelContext...")
        modelContext = ModelContext(container)
        
        if modelContext != nil {
            print("✅ ModelContext created successfully")
        } else {
            print("❌ ModelContext creation failed")
            throw DataManagerError.contextNotAvailable
        }
        
        print("✅ DataManager setup completed successfully")
        print("📊 Final status:")
        print("   - ModelContainer: \(modelContainer != nil ? "✅" : "❌")")
        print("   - ModelContext: \(modelContext != nil ? "✅" : "❌")")
    }
    
    /// モデルコンテキストを取得
    func getModelContext() -> ModelContext? {
        return modelContext
    }
    
    /// データベースの状態を確認
    func checkDatabaseStatus() {
        print("🔍 Checking database status...")
        print("   ModelContainer: \(modelContainer != nil ? "✅ Available" : "❌ Nil")")
        print("   ModelContext: \(modelContext != nil ? "✅ Available" : "❌ Nil")")
        
        guard let context = modelContext else {
            print("❌ ModelContext is nil - DataManager may not be properly initialized")
            return
        }
        
        // 各モデルのレコード数を確認
        do {
            let userCount = try context.fetchCount(FetchDescriptor<User>())
            let profileCount = try context.fetchCount(FetchDescriptor<Profile>())
            let mediaCount = try context.fetchCount(FetchDescriptor<Media>())
            let promptCount = try context.fetchCount(FetchDescriptor<Prompt>())
            
            print("📊 Database Status:")
            print("   Users: \(userCount)")
            print("   Profiles: \(profileCount)")
            print("   Media: \(mediaCount)")
            print("   Prompts: \(promptCount)")
        } catch {
            print("❌ Error checking database status: \(error)")
        }
    }
    
    /// 開発用ダミーデータを作成
    func createDummyData() throws {
        print("🏗️ Starting dummy data creation...")
        guard let context = modelContext else {
            throw DataManagerError.contextNotAvailable
        }
        
        // 既存のダミーデータがあるかチェック
        let existingUsers = try context.fetch(FetchDescriptor<User>())
        if !existingUsers.isEmpty {
            print("⚠️ Dummy data already exists. Skipping creation.")
            return
        }
        
        print("🏗️ Creating dummy data...")
        
        // ダミーユーザー作成
        let user = User(
            email: "test@example.com",
            phoneNumber: "+819012345678"
        )
        user.markAsCurrentUser()
        context.insert(user)
        
        // ダミープロフィール作成
        let profile = Profile(
            firstName: "太郎",
            age: 28
        )
        profile.bio = "よろしくお願いします！"
        profile.jobTitle = "ソフトウェアエンジニア"
        profile.location = "東京"
        user.profile = profile
        context.insert(profile)
        
        // ダミーメディア作成
        let photo1 = Media.photo(url: "https://example.com/photo1.jpg", order: 1, isMain: true)
        let photo2 = Media.photo(url: "https://example.com/photo2.jpg", order: 2)
        profile.addMedia(photo1)
        profile.addMedia(photo2)
        context.insert(photo1)
        context.insert(photo2)
        
        // ダミープロンプト作成
        let prompt1 = Prompt.fromPredefined(PredefinedPrompt.all[0], order: 1)
        prompt1.setTextAnswer("健康で幸せな人生を送ることです")
        profile.addPrompt(prompt1)
        context.insert(prompt1)
        
        // 保存
        try context.save()
        
        print("✅ Dummy data created successfully")
        checkDatabaseStatus()
    }
    
    /// データベースをクリア（開発用）
    func clearAllData() throws {
        guard let context = modelContext else {
            throw DataManagerError.contextNotAvailable
        }
        
        print("🗑️ Clearing all data...")
        
        // 全てのモデルを削除
        try context.delete(model: User.self)
        try context.delete(model: Profile.self)
        try context.delete(model: Media.self)
        try context.delete(model: Prompt.self)
        try context.delete(model: Item.self) // 既存モデル
        
        try context.save()
        
        print("✅ All data cleared")
        checkDatabaseStatus()
    }
}

// MARK: - Errors

enum DataManagerError: LocalizedError {
    case containerCreationFailed
    case contextNotAvailable
    
    var errorDescription: String? {
        switch self {
        case .containerCreationFailed:
            return "SwiftData ModelContainer の作成に失敗しました"
        case .contextNotAvailable:
            return "ModelContext が利用できません"
        }
    }
}

// MARK: - Extensions

extension ModelContext {
    /// 指定したモデルの全データを削除
    func delete<T: PersistentModel>(model: T.Type) throws {
        try delete(model: model, where: nil)
    }
    
    /// 条件指定でデータを削除
    func delete<T: PersistentModel>(model: T.Type, where predicate: Predicate<T>?) throws {
        let descriptor = FetchDescriptor<T>(predicate: predicate)
        let objects = try fetch(descriptor)
        
        for object in objects {
            delete(object)
        }
    }
}