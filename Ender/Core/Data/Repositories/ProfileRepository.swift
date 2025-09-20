import Foundation
import SwiftData

@MainActor
protocol ProfileRepositoryProtocol: ObservableObject {
    func getCurrentUserProfile() -> Profile?
    func createProfile(for user: User, firstName: String, age: Int) async throws -> Profile
    func updateProfile(_ profile: Profile) async throws
    func deleteProfile(_ profile: Profile) async throws
    func getProfilesForDiscovery(excludingUserId: String, limit: Int) -> [Profile]
    func searchProfiles(query: String, limit: Int) -> [Profile]
}

@MainActor
final class ProfileRepository: ProfileRepositoryProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext? = nil) {
        if let context = modelContext {
            self.modelContext = context
        } else {
            guard let context = DataManager.shared.getModelContext() else {
                fatalError("ModelContext is not available")
            }
            self.modelContext = context
        }
    }
    
    // MARK: - Current User Profile Operations
    
    /// 現在のユーザーのプロフィールを取得
    func getCurrentUserProfile() -> Profile? {
        let descriptor = FetchDescriptor<Profile>(
            predicate: #Predicate<Profile> { profile in
                profile.user?.isCurrentUser == true
            }
        )
        
        do {
            let profiles = try modelContext.fetch(descriptor)
            return profiles.first
        } catch {
            print("❌ Error fetching current user profile: \(error)")
            return nil
        }
    }
    
    /// プロフィールを作成
    func createProfile(for user: User, firstName: String, age: Int) async throws -> Profile {
        // 既存のプロフィールがあるかチェック
        if user.profile != nil {
            throw RepositoryError.creationFailed("ユーザーは既にプロフィールを持っています")
        }
        
        let profile = Profile(firstName: firstName, age: age)
        user.profile = profile
        
        modelContext.insert(profile)
        
        do {
            try modelContext.save()
            print("✅ Profile created for user: \(user.email)")
            return profile
        } catch {
            print("❌ Error creating profile: \(error)")
            throw RepositoryError.creationFailed(error.localizedDescription)
        }
    }
    
    /// プロフィール情報を更新
    func updateProfile(_ profile: Profile) async throws {
        profile.calculateCompletionPercentage()
        
        do {
            try modelContext.save()
            print("✅ Profile updated: \(profile.firstName)")
        } catch {
            print("❌ Error updating profile: \(error)")
            throw RepositoryError.updateFailed(error.localizedDescription)
        }
    }
    
    /// プロフィールを削除
    func deleteProfile(_ profile: Profile) async throws {
        modelContext.delete(profile)
        
        do {
            try modelContext.save()
            print("✅ Profile deleted")
        } catch {
            print("❌ Error deleting profile: \(error)")
            throw RepositoryError.deletionFailed(error.localizedDescription)
        }
    }
    
    // MARK: - Discovery Operations
    
    /// 発見用のプロフィールを取得（現在のユーザーを除外）
    func getProfilesForDiscovery(excludingUserId: String, limit: Int = 20) -> [Profile] {
        var descriptor = FetchDescriptor<Profile>(
            predicate: #Predicate<Profile> { profile in
                profile.user?.id != excludingUserId &&
                profile.isProfileComplete == true &&
                profile.user?.isCurrentUser == false
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching discovery profiles: \(error)")
            return []
        }
    }
    
    /// プロフィールを検索
    func searchProfiles(query: String, limit: Int = 10) -> [Profile] {        
        // SwiftDataの制限により、シンプルなpredicateを使用してクライアント側でフィルタリング
        let descriptor = FetchDescriptor<Profile>(
            sortBy: [SortDescriptor(\.firstName)]
        )
        
        do {
            let allProfiles = try modelContext.fetch(descriptor)
            let lowercaseQuery = query.lowercased()
            
            let filteredProfiles = allProfiles.filter { profile in
                profile.firstName.lowercased().contains(lowercaseQuery) ||
                (profile.bio?.lowercased().contains(lowercaseQuery) ?? false) ||
                (profile.jobTitle?.lowercased().contains(lowercaseQuery) ?? false)
            }
            
            return Array(filteredProfiles.prefix(limit))
        } catch {
            print("❌ Error searching profiles: \(error)")
            return []
        }
    }
    
    /// 年齢範囲でプロフィールをフィルタ
    func getProfilesByAgeRange(minAge: Int, maxAge: Int, excludingUserId: String, limit: Int = 20) -> [Profile] {
        var descriptor = FetchDescriptor<Profile>(
            predicate: #Predicate<Profile> { profile in
                profile.age >= minAge &&
                profile.age <= maxAge &&
                profile.user?.id != excludingUserId &&
                profile.isProfileComplete == true
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching profiles by age range: \(error)")
            return []
        }
    }
    
    /// 場所でプロフィールをフィルタ（TODO: 位置情報実装後）
    func getProfilesByLocation(location: String, excludingUserId: String, limit: Int = 20) -> [Profile] {
        var descriptor = FetchDescriptor<Profile>(
            predicate: #Predicate<Profile> { profile in
                profile.location != nil &&
                profile.location!.contains(location) &&
                profile.user?.id != excludingUserId &&
                profile.isProfileComplete == true
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching profiles by location: \(error)")
            return []
        }
    }
    
    // MARK: - Profile Management
    
    /// プロフィールの基本情報を更新
    func updateBasicInfo(
        for profile: Profile,
        firstName: String? = nil,
        age: Int? = nil,
        bio: String? = nil,
        jobTitle: String? = nil,
        company: String? = nil,
        education: String? = nil,
        height: Int? = nil,
        location: String? = nil
    ) async throws {
        profile.updateBasicInfo(
            firstName: firstName,
            age: age,
            bio: bio,
            jobTitle: jobTitle,
            company: company,
            education: education,
            height: height,
            location: location
        )
        
        try await updateProfile(profile)
    }
    
    /// プロフィールにメディアを追加
    func addMedia(to profile: Profile, media: Media) async throws {
        profile.addMedia(media)
        modelContext.insert(media)
        
        try await updateProfile(profile)
        print("✅ Media added to profile: \(media.type.displayName)")
    }
    
    /// プロフィールにプロンプトを追加
    func addPrompt(to profile: Profile, prompt: Prompt) async throws {
        profile.addPrompt(prompt)
        modelContext.insert(prompt)
        
        try await updateProfile(profile)
        print("✅ Prompt added to profile: \(prompt.question)")
    }
    
    // MARK: - Statistics
    
    /// 総プロフィール数
    func getTotalProfileCount() -> Int {
        let descriptor = FetchDescriptor<Profile>()
        
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            print("❌ Error counting profiles: \(error)")
            return 0
        }
    }
    
    /// 完成プロフィール数
    func getCompleteProfileCount() -> Int {
        let descriptor = FetchDescriptor<Profile>(
            predicate: #Predicate<Profile> { profile in
                profile.isProfileComplete == true
            }
        )
        
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            print("❌ Error counting complete profiles: \(error)")
            return 0
        }
    }
    
    /// 平均プロフィール完成度
    func getAverageProfileCompletionPercentage() -> Double {
        let descriptor = FetchDescriptor<Profile>()
        
        do {
            let profiles = try modelContext.fetch(descriptor)
            guard !profiles.isEmpty else { return 0.0 }
            
            let totalPercentage = profiles.reduce(0) { $0 + $1.profileCompletionPercentage }
            return Double(totalPercentage) / Double(profiles.count)
        } catch {
            print("❌ Error calculating average completion percentage: \(error)")
            return 0.0
        }
    }
}