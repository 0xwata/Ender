import Foundation
import SwiftData

@Model
final class Like {
    @Attribute(.unique) var id: String
    var createdAt: Date
    var likeType: LikeType
    var isMatual: Bool = false
    var matchedAt: Date?
    
    @Relationship(deleteRule: .nullify) 
    var sender: User?
    
    @Relationship(deleteRule: .nullify)
    var receiver: User?
    
    init(sender: User, receiver: User, likeType: LikeType) {
        self.id = UUID().uuidString
        self.createdAt = Date()
        self.likeType = likeType
        self.sender = sender
        self.receiver = receiver
    }
    
    func checkForMatch() -> Bool {
        guard let sender = sender, 
              let receiver = receiver else { return false }
        
        let reciprocalLike = receiver.sentLikes?.first { like in
            like.receiver?.id == sender.id && like.likeType != .pass
        }
        
        if reciprocalLike != nil {
            self.isMatual = true
            self.matchedAt = Date()
            reciprocalLike?.isMatual = true
            reciprocalLike?.matchedAt = Date()
            return true
        }
        
        return false
    }
}

enum LikeType: String, Codable, CaseIterable {
    case like = "like"
    case superLike = "super_like" 
    case pass = "pass"
    
    var displayName: String {
        switch self {
        case .like:
            return "いいね"
        case .superLike:
            return "スーパーいいね"
        case .pass:
            return "パス"
        }
    }
    
    var emoji: String {
        switch self {
        case .like:
            return "❤️"
        case .superLike:
            return "⭐"
        case .pass:
            return "👎"
        }
    }
}