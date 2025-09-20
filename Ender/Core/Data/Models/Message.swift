import Foundation
import SwiftData

@Model
final class Message {
    @Attribute(.unique) var id: String
    var content: String
    var messageType: MessageType
    var createdAt: Date
    var isRead: Bool = false
    var readAt: Date?
    var isDelivered: Bool = false
    var deliveredAt: Date?
    var mediaUrl: String?
    
    @Relationship(deleteRule: .nullify)
    var sender: User?
    
    @Relationship(deleteRule: .nullify)
    var match: Match?
    
    init(content: String, messageType: MessageType, sender: User, match: Match) {
        self.id = UUID().uuidString
        self.content = content
        self.messageType = messageType
        self.createdAt = Date()
        self.sender = sender
        self.match = match
    }
    
    func markAsRead() {
        isRead = true
        readAt = Date()
    }
    
    func markAsDelivered() {
        isDelivered = true
        deliveredAt = Date()
    }
    
    func isFromUser(_ userId: String) -> Bool {
        return sender?.id == userId
    }
    
    var displayContent: String {
        switch messageType {
        case .text:
            return content
        case .media:
            return "📷 写真"
        case .voice:
            return "🎤 音声メッセージ"
        case .gif:
            return "🎬 GIF"
        case .system:
            return content
        }
    }
}

enum MessageType: String, Codable, CaseIterable {
    case text = "text"
    case media = "media"
    case voice = "voice"
    case gif = "gif"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .text:
            return "テキスト"
        case .media:
            return "メディア"
        case .voice:
            return "音声"
        case .gif:
            return "GIF"
        case .system:
            return "システム"
        }
    }
}