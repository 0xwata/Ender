import Foundation
import SwiftData

@Model
final class User {
    @Attribute(.unique) var id: String
    var email: String
    var phoneNumber: String?
    var isCurrentUser: Bool = false
    var createdAt: Date
    var updatedAt: Date
    var lastActiveAt: Date?
    
    // Relationships
    @Relationship(deleteRule: .cascade) var profile: Profile?
    @Relationship(deleteRule: .cascade) var preferences: UserPreferences?
    @Relationship(deleteRule: .cascade) var subscription: Subscription?
    @Relationship(deleteRule: .cascade) var sentLikes: [Like]? = []
    @Relationship(deleteRule: .nullify) var receivedLikes: [Like]? = []
    @Relationship(deleteRule: .cascade) var sentMessages: [Message]? = []
    
    init(id: String = UUID().uuidString, email: String, phoneNumber: String? = nil) {
        self.id = id
        self.email = email
        self.phoneNumber = phoneNumber
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // MARK: - Computed Properties
    
    /// ユーザーがアクティブかどうか（24時間以内）
    var isActive: Bool {
        guard let lastActive = lastActiveAt else { return false }
        return Date().timeIntervalSince(lastActive) < 24 * 60 * 60
    }
    
    /// プロフィールが完成しているか
    var hasCompleteProfile: Bool {
        profile?.isProfileComplete == true
    }
    
    /// 現在のユーザーかどうかを更新
    func markAsCurrentUser() {
        isCurrentUser = true
        updateLastActiveTime()
    }
    
    /// 最後のアクティブ時間を更新
    func updateLastActiveTime() {
        lastActiveAt = Date()
        updatedAt = Date()
    }
}