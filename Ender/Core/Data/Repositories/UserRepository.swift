import Foundation
import SwiftData

@MainActor
protocol UserRepositoryProtocol: ObservableObject {
    func getCurrentUser() -> User?
    func createUser(email: String, phoneNumber: String?) async throws -> User
    func updateUser(_ user: User) async throws
    func deleteCurrentUser() async throws
    func getAllUsers() -> [User]
    func findUser(by id: String) -> User?
}

@MainActor
final class UserRepository: UserRepositoryProtocol {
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
    
    // MARK: - Current User Operations
    
    /// 現在のユーザーを取得
    func getCurrentUser() -> User? {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.isCurrentUser == true }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            return users.first
        } catch {
            print("❌ Error fetching current user: \(error)")
            return nil
        }
    }
    
    /// 新規ユーザーを作成
    func createUser(email: String, phoneNumber: String? = nil) async throws -> User {
        // 既存の現在ユーザーをfalseに設定
        if let existingUser = getCurrentUser() {
            existingUser.isCurrentUser = false
        }
        
        let user = User(email: email, phoneNumber: phoneNumber)
        user.markAsCurrentUser()
        
        modelContext.insert(user)
        
        do {
            try modelContext.save()
            print("✅ User created: \(user.email)")
            return user
        } catch {
            print("❌ Error creating user: \(error)")
            throw RepositoryError.creationFailed(error.localizedDescription)
        }
    }
    
    /// ユーザー情報を更新
    func updateUser(_ user: User) async throws {
        user.updatedAt = Date()
        
        do {
            try modelContext.save()
            print("✅ User updated: \(user.email)")
        } catch {
            print("❌ Error updating user: \(error)")
            throw RepositoryError.updateFailed(error.localizedDescription)
        }
    }
    
    /// 現在のユーザーを削除
    func deleteCurrentUser() async throws {
        guard let user = getCurrentUser() else {
            throw RepositoryError.userNotFound
        }
        
        modelContext.delete(user)
        
        do {
            try modelContext.save()
            print("✅ Current user deleted")
        } catch {
            print("❌ Error deleting user: \(error)")
            throw RepositoryError.deletionFailed(error.localizedDescription)
        }
    }
    
    // MARK: - General User Operations
    
    /// 全ユーザーを取得
    func getAllUsers() -> [User] {
        let descriptor = FetchDescriptor<User>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching all users: \(error)")
            return []
        }
    }
    
    /// IDでユーザーを検索
    func findUser(by id: String) -> User? {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.id == id
            }
        )
        
        do {
            let users = try modelContext.fetch(descriptor)
            return users.first
        } catch {
            print("❌ Error finding user by ID: \(error)")
            return nil
        }
    }
    
    /// アクティブユーザーを取得（24時間以内にアクティブ）
    func getActiveUsers() -> [User] {
        let oneDayAgo = Date().addingTimeInterval(-24 * 60 * 60)
        
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.lastActiveAt != nil && user.lastActiveAt! > oneDayAgo
            },
            sortBy: [SortDescriptor(\.lastActiveAt, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ Error fetching active users: \(error)")
            return []
        }
    }
    
    /// ユーザーのアクティブ状態を更新
    func updateUserActivity(for user: User) async throws {
        user.updateLastActiveTime()
        try await updateUser(user)
    }
    
    // MARK: - Statistics
    
    /// 総ユーザー数を取得
    func getTotalUserCount() -> Int {
        let descriptor = FetchDescriptor<User>()
        
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            print("❌ Error counting users: \(error)")
            return 0
        }
    }
    
    /// 完成プロフィールを持つユーザー数
    func getCompleteProfileUserCount() -> Int {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { user in
                user.profile?.isProfileComplete == true
            }
        )
        
        do {
            return try modelContext.fetchCount(descriptor)
        } catch {
            print("❌ Error counting complete profile users: \(error)")
            return 0
        }
    }
}

// MARK: - Repository Errors

enum RepositoryError: LocalizedError {
    case userNotFound
    case creationFailed(String)
    case updateFailed(String)
    case deletionFailed(String)
    case contextNotAvailable
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "ユーザーが見つかりません"
        case .creationFailed(let detail):
            return "ユーザーの作成に失敗しました: \(detail)"
        case .updateFailed(let detail):
            return "ユーザーの更新に失敗しました: \(detail)"
        case .deletionFailed(let detail):
            return "ユーザーの削除に失敗しました: \(detail)"
        case .contextNotAvailable:
            return "データベースコンテキストが利用できません"
        }
    }
}