import Foundation
import SwiftData

@Model
final class Profile {
    @Attribute(.unique) var id: String
    var firstName: String
    var age: Int
    var bio: String?
    var jobTitle: String?
    var company: String?
    var education: String?
    var height: Int? // cm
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
    
    init(id: String = UUID().uuidString, firstName: String, age: Int) {
        self.id = id
        self.firstName = firstName
        self.age = age
        self.createdAt = Date()
        self.updatedAt = Date()
        calculateCompletionPercentage()
    }
    
    // MARK: - Computed Properties
    
    /// 写真のみを取得
    var photos: [Media] {
        media.filter { $0.type == .photo }.sorted { $0.order < $1.order }
    }
    
    /// 動画のみを取得
    var videos: [Media] {
        media.filter { $0.type == .video }.sorted { $0.order < $1.order }
    }
    
    /// メイン写真を取得
    var mainPhoto: Media? {
        photos.first { $0.isMainPhoto } ?? photos.first
    }
    
    /// 回答済みプロンプトを取得
    var answeredPrompts: [Prompt] {
        prompts.filter { $0.isAnswered }.sorted { $0.order < $1.order }
    }
    
    /// 未回答プロンプトを取得
    var unansweredPrompts: [Prompt] {
        prompts.filter { !$0.isAnswered }.sorted { $0.order < $1.order }
    }
    
    /// プロフィールの完成度を計算
    func calculateCompletionPercentage() {
        var completedFields = 0
        let totalFields = 10
        
        // 必須フィールドのチェック
        if !firstName.isEmpty { completedFields += 1 }
        if age > 0 { completedFields += 1 }
        if bio != nil && !bio!.isEmpty { completedFields += 1 }
        if jobTitle != nil && !jobTitle!.isEmpty { completedFields += 1 }
        if location != nil && !location!.isEmpty { completedFields += 1 }
        
        // メディア関連
        if photos.count >= 3 { completedFields += 2 } // 写真は重要なので2ポイント
        else if photos.count >= 1 { completedFields += 1 }
        
        // プロンプト関連
        if answeredPrompts.count >= 3 { completedFields += 2 } // プロンプトも重要
        else if answeredPrompts.count >= 1 { completedFields += 1 }
        
        profileCompletionPercentage = Int((Double(completedFields) / Double(totalFields)) * 100)
        isProfileComplete = profileCompletionPercentage >= 70 // 70%以上で完成とみなす
        updatedAt = Date()
    }
    
    /// メディアを追加
    func addMedia(_ media: Media) {
        self.media.append(media)
        calculateCompletionPercentage()
    }
    
    /// プロンプトを追加
    func addPrompt(_ prompt: Prompt) {
        self.prompts.append(prompt)
        calculateCompletionPercentage()
    }
    
    /// 基本情報を更新
    func updateBasicInfo(
        firstName: String? = nil,
        age: Int? = nil,
        bio: String? = nil,
        jobTitle: String? = nil,
        company: String? = nil,
        education: String? = nil,
        height: Int? = nil,
        location: String? = nil
    ) {
        if let firstName = firstName { self.firstName = firstName }
        if let age = age { self.age = age }
        if let bio = bio { self.bio = bio }
        if let jobTitle = jobTitle { self.jobTitle = jobTitle }
        if let company = company { self.company = company }
        if let education = education { self.education = education }
        if let height = height { self.height = height }
        if let location = location { self.location = location }
        
        calculateCompletionPercentage()
    }
}