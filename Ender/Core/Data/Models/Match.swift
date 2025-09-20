import Foundation
import SwiftData

@Model
final class Match {
    @Attribute(.unique) var id: String
    var createdAt: Date
    var isActive: Bool = true
    var lastMessageAt: Date?
    var unreadCount: Int = 0
    
    @Relationship(deleteRule: .nullify)
    var user1: User?
    
    @Relationship(deleteRule: .nullify) 
    var user2: User?
    
    @Relationship(deleteRule: .cascade)
    var messages: [Message]? = []
    
    init(user1: User, user2: User) {
        self.id = UUID().uuidString
        self.createdAt = Date()
        self.user1 = user1
        self.user2 = user2
    }
    
    func getOtherUser(currentUserId: String) -> User? {
        if user1?.id == currentUserId {
            return user2
        } else if user2?.id == currentUserId {
            return user1
        }
        return nil
    }
    
    func getLastMessage() -> Message? {
        return messages?.sorted(by: { $0.createdAt > $1.createdAt }).first
    }
    
    func updateLastMessageTime() {
        lastMessageAt = Date()
    }
    
    func incrementUnreadCount() {
        unreadCount += 1
    }
    
    func markAsRead() {
        unreadCount = 0
    }
    
    func deactivate() {
        isActive = false
    }
    
    func isParticipant(userId: String) -> Bool {
        return user1?.id == userId || user2?.id == userId
    }
}