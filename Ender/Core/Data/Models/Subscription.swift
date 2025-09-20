import Foundation
import SwiftData

@Model
final class Subscription {
    @Attribute(.unique) var id: String
    var subscriptionType: SubscriptionType
    var status: SubscriptionStatus
    var startDate: Date
    var endDate: Date
    var autoRenew: Bool = true
    var transactionId: String?
    var receiptData: String?
    var createdAt: Date
    var updatedAt: Date
    
    // Premium features usage tracking
    var superLikesUsed: Int = 0
    var boostsUsed: Int = 0
    var rewindsUsed: Int = 0
    var passportUsed: Bool = false
    
    @Relationship(deleteRule: .nullify)
    var user: User?
    
    init(subscriptionType: SubscriptionType, startDate: Date, endDate: Date) {
        self.id = UUID().uuidString
        self.subscriptionType = subscriptionType
        self.status = .active
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    var isActive: Bool {
        status == .active && endDate > Date()
    }
    
    var isExpired: Bool {
        endDate < Date()
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: Date(), to: endDate)
        return max(0, components.day ?? 0)
    }
    
    func hasFeature(_ feature: PremiumFeature) -> Bool {
        guard isActive else { return false }
        return subscriptionType.includedFeatures.contains(feature)
    }
    
    func canUseSuperLike() -> Bool {
        guard hasFeature(.unlimitedSuperLikes) else {
            return superLikesUsed < subscriptionType.superLikesPerMonth
        }
        return true
    }
    
    func useSuperLike() {
        if !hasFeature(.unlimitedSuperLikes) {
            superLikesUsed += 1
        }
        updatedAt = Date()
    }
    
    func canUseBoost() -> Bool {
        return hasFeature(.boost) && boostsUsed < subscriptionType.boostsPerMonth
    }
    
    func useBoost() {
        if hasFeature(.boost) {
            boostsUsed += 1
            updatedAt = Date()
        }
    }
    
    func canUseRewind() -> Bool {
        return hasFeature(.rewind) && rewindsUsed < subscriptionType.rewindsPerMonth
    }
    
    func useRewind() {
        if hasFeature(.rewind) {
            rewindsUsed += 1
            updatedAt = Date()
        }
    }
    
    func resetMonthlyUsage() {
        superLikesUsed = 0
        boostsUsed = 0
        rewindsUsed = 0
        updatedAt = Date()
    }
    
    func cancel() {
        autoRenew = false
        updatedAt = Date()
    }
    
    func expire() {
        status = .expired
        updatedAt = Date()
    }
}

enum SubscriptionType: String, Codable, CaseIterable {
    case free = "free"
    case preferred = "preferred"
    case hinge_x = "hinge_x"
    
    var displayName: String {
        switch self {
        case .free:
            return "フリープラン"
        case .preferred:
            return "Preferred"
        case .hinge_x:
            return "HingeX"
        }
    }
    
    var monthlyPrice: Double {
        switch self {
        case .free:
            return 0.0
        case .preferred:
            return 29.99
        case .hinge_x:
            return 49.99
        }
    }
    
    var superLikesPerMonth: Int {
        switch self {
        case .free:
            return 1
        case .preferred:
            return 5
        case .hinge_x:
            return 0 // unlimited
        }
    }
    
    var boostsPerMonth: Int {
        switch self {
        case .free:
            return 0
        case .preferred:
            return 1
        case .hinge_x:
            return 2
        }
    }
    
    var rewindsPerMonth: Int {
        switch self {
        case .free:
            return 0
        case .preferred:
            return 1
        case .hinge_x:
            return 0 // unlimited
        }
    }
    
    var includedFeatures: [PremiumFeature] {
        switch self {
        case .free:
            return []
        case .preferred:
            return [.seeWhoLikesYou, .boost, .rewind, .advancedFilters]
        case .hinge_x:
            return [.seeWhoLikesYou, .unlimitedSuperLikes, .boost, .rewind, .advancedFilters, .priorityLikes, .readReceipts]
        }
    }
}

enum SubscriptionStatus: String, Codable, CaseIterable {
    case active = "active"
    case expired = "expired" 
    case cancelled = "cancelled"
    case suspended = "suspended"
    
    var displayName: String {
        switch self {
        case .active:
            return "アクティブ"
        case .expired:
            return "期限切れ"
        case .cancelled:
            return "キャンセル済み"
        case .suspended:
            return "停止中"
        }
    }
}

enum PremiumFeature: String, Codable, CaseIterable {
    case seeWhoLikesYou = "see_who_likes_you"
    case unlimitedSuperLikes = "unlimited_super_likes"
    case boost = "boost"
    case rewind = "rewind"
    case advancedFilters = "advanced_filters"
    case priorityLikes = "priority_likes"
    case readReceipts = "read_receipts"
    
    var displayName: String {
        switch self {
        case .seeWhoLikesYou:
            return "いいねを見る"
        case .unlimitedSuperLikes:
            return "無制限スーパーいいね"
        case .boost:
            return "ブースト"
        case .rewind:
            return "リワインド"
        case .advancedFilters:
            return "高度なフィルター"
        case .priorityLikes:
            return "優先いいね"
        case .readReceipts:
            return "既読通知"
        }
    }
    
    var description: String {
        switch self {
        case .seeWhoLikesYou:
            return "あなたにいいねした人を確認できます"
        case .unlimitedSuperLikes:
            return "スーパーいいねを無制限で使用できます"
        case .boost:
            return "30分間プロフィールを上位表示します"
        case .rewind:
            return "間違ったスワイプを取り消せます"
        case .advancedFilters:
            return "詳細な条件でフィルタリングできます"
        case .priorityLikes:
            return "あなたのいいねが優先表示されます"
        case .readReceipts:
            return "メッセージの既読状況を確認できます"
        }
    }
}