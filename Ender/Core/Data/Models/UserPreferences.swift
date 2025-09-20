import Foundation
import SwiftData

@Model
final class UserPreferences {
    @Attribute(.unique) var id: String
    var createdAt: Date
    var updatedAt: Date
    
    // Discovery Preferences
    var minAge: Int = 22
    var maxAge: Int = 35
    var maxDistance: Int = 50 // km
    var showMeOn: Bool = true
    var onlyShowVerified: Bool = false
    var onlyShowRecentlyActive: Bool = false
    
    // Notification Preferences
    var pushNotificationsEnabled: Bool = true
    var emailNotificationsEnabled: Bool = true
    var newMatchesNotification: Bool = true
    var messagesNotification: Bool = true
    var likesNotification: Bool = true
    var superLikesNotification: Bool = true
    var topPicksNotification: Bool = true
    
    // Privacy Preferences
    var showAge: Bool = true
    var showDistance: Bool = true
    var showLastActive: Bool = true
    var incognitoMode: Bool = false
    var readReceiptsEnabled: Bool = true
    
    // Filter Preferences
    var dealBreakers: [String] = []
    var mustHaves: [String] = []
    var preferredEducationLevels: [String] = []
    var preferredLifestyles: [String] = []
    
    @Relationship(deleteRule: .nullify)
    var user: User?
    
    init() {
        self.id = UUID().uuidString
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    func updateDiscoverySettings(
        minAge: Int? = nil,
        maxAge: Int? = nil,
        maxDistance: Int? = nil,
        showMeOn: Bool? = nil
    ) {
        if let minAge = minAge { self.minAge = minAge }
        if let maxAge = maxAge { self.maxAge = maxAge }
        if let maxDistance = maxDistance { self.maxDistance = maxDistance }
        if let showMeOn = showMeOn { self.showMeOn = showMeOn }
        self.updatedAt = Date()
    }
    
    func updateNotificationSettings(
        pushEnabled: Bool? = nil,
        emailEnabled: Bool? = nil,
        newMatches: Bool? = nil,
        messages: Bool? = nil
    ) {
        if let pushEnabled = pushEnabled { self.pushNotificationsEnabled = pushEnabled }
        if let emailEnabled = emailEnabled { self.emailNotificationsEnabled = emailEnabled }
        if let newMatches = newMatches { self.newMatchesNotification = newMatches }
        if let messages = messages { self.messagesNotification = messages }
        self.updatedAt = Date()
    }
    
    func updatePrivacySettings(
        showAge: Bool? = nil,
        showDistance: Bool? = nil,
        incognito: Bool? = nil,
        readReceipts: Bool? = nil
    ) {
        if let showAge = showAge { self.showAge = showAge }
        if let showDistance = showDistance { self.showDistance = showDistance }
        if let incognito = incognito { self.incognitoMode = incognito }
        if let readReceipts = readReceipts { self.readReceiptsEnabled = readReceipts }
        self.updatedAt = Date()
    }
    
    func addDealBreaker(_ dealBreaker: String) {
        if !dealBreakers.contains(dealBreaker) {
            dealBreakers.append(dealBreaker)
            updatedAt = Date()
        }
    }
    
    func removeDealBreaker(_ dealBreaker: String) {
        dealBreakers.removeAll { $0 == dealBreaker }
        updatedAt = Date()
    }
    
    func addMustHave(_ mustHave: String) {
        if !mustHaves.contains(mustHave) {
            mustHaves.append(mustHave)
            updatedAt = Date()
        }
    }
    
    func removeMustHave(_ mustHave: String) {
        mustHaves.removeAll { $0 == mustHave }
        updatedAt = Date()
    }
}