import SwiftUI

struct TabBarView: View {
    @State private var selectedTab: TabItem = .discover
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Content Area
            Group {
                switch selectedTab {
                case .discover:
                    FeedView()
                case .likes:
                    LikesView()
                case .messages:
                    MessagesView()
                case .profile:
                    ProfileView()
                #if DEBUG
                case .debug:
                    DebugView()
                #endif
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Bottom Navigation Bar
            BottomBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

// MARK: - Placeholder Views (to be implemented)
struct FeedView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
            VStack {
                Text("発見")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("ここにユーザーフィードが表示されます")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct LikesView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
            VStack {
                Text("いいね")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("受信したいいねが表示されます")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct MessagesView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
            VStack {
                Text("メッセージ")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("マッチした相手とのチャットが表示されます")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct ProfileView: View {
    var body: some View {
        ZStack {
            Color(.systemBackground)
            VStack {
                Text("プロフィール")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("自分のプロフィール設定画面です")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
}

#if DEBUG
struct DebugView: View {
    var body: some View {
        NavigationView {
            List {
                Section("認証・オンボーディング") {
                    DebugNavigationRow(title: "オンボーディング", destination: OnboardingDebugView())
                    DebugNavigationRow(title: "認証画面", destination: AuthenticationDebugView())
                }
                
                Section("プロフィール関連") {
                    DebugNavigationRow(title: "プロフィール作成", destination: ProfileCreationDebugView())
                    DebugNavigationRow(title: "パーソナライゼーション", destination: PersonalizationDebugView())
                    DebugNavigationRow(title: "写真アップロード", destination: UploadDebugView())
                }
                
                Section("メイン機能") {
                    DebugNavigationRow(title: "フィード画面", destination: FeedDebugView())
                    DebugNavigationRow(title: "プロフィール詳細", destination: ProfileDetailDebugView())
                    DebugNavigationRow(title: "メッセージング", destination: MessagingDebugView())
                }
                
                Section("設定・その他") {
                    DebugNavigationRow(title: "設定画面", destination: SettingsDebugView())
                    DebugNavigationRow(title: "プレミアム機能", destination: PremiumDebugView())
                }
                
                Section("データベース") {
                    Button("ダミーデータ追加") {
                        print("🔄 Button tapped: Creating dummy data...")
                        Task {
                            do {
                                try await DataManager.shared.createDummyData()
                                print("✅ Dummy data created from debug menu")
                            } catch {
                                print("❌ Failed to create dummy data: \(error)")
                            }
                        }
                    }
                    
                    Button("ローカルデータクリア") {
                        print("🔄 Button tapped: Clearing local data...")
                        Task {
                            do {
                                try await DataManager.shared.clearAllData()
                                print("✅ Local data cleared from debug menu")
                            } catch {
                                print("❌ Failed to clear local data: \(error)")
                            }
                        }
                    }
                    
                    Button("データベース状態確認") {
                        print("🔄 Button tapped: Checking database status...")
                        Task {
                            await DataManager.shared.checkDatabaseStatus()
                        }
                    }
                }
                
                Section("Repository テスト") {
                    Button("UserRepository テスト") {
                        print("🧪 Testing UserRepository...")
                        Task {
                            await testUserRepository()
                        }
                    }
                    
                    Button("ProfileRepository テスト") {
                        print("🧪 Testing ProfileRepository...")
                        Task {
                            await testProfileRepository()
                        }
                    }
                    
                    Button("MediaRepository テスト") {
                        print("🧪 Testing MediaRepository...")
                        Task {
                            await testMediaRepository()
                        }
                    }
                }
            }
            .navigationTitle("🔨 開発メニュー")
        }
    }
}

struct DebugNavigationRow<Destination: View>: View {
    let title: String
    let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Debug Placeholder Views
struct OnboardingDebugView: View {
    var body: some View {
        Text("オンボーディング画面のテスト")
            .navigationTitle("オンボーディング")
    }
}

struct AuthenticationDebugView: View {
    var body: some View {
        Text("認証画面のテスト")
            .navigationTitle("認証")
    }
}

struct ProfileCreationDebugView: View {
    var body: some View {
        Text("プロフィール作成画面のテスト")
            .navigationTitle("プロフィール作成")
    }
}

struct PersonalizationDebugView: View {
    var body: some View {
        Text("パーソナライゼーション画面のテスト")
            .navigationTitle("パーソナライゼーション")
    }
}

struct UploadDebugView: View {
    var body: some View {
        Text("写真アップロード画面のテスト")
            .navigationTitle("写真アップロード")
    }
}

struct FeedDebugView: View {
    var body: some View {
        Text("フィード画面のテスト")
            .navigationTitle("フィード")
    }
}

struct ProfileDetailDebugView: View {
    var body: some View {
        Text("プロフィール詳細画面のテスト")
            .navigationTitle("プロフィール詳細")
    }
}

struct MessagingDebugView: View {
    var body: some View {
        Text("メッセージング画面のテスト")
            .navigationTitle("メッセージング")
    }
}

struct SettingsDebugView: View {
    var body: some View {
        Text("設定画面のテスト")
            .navigationTitle("設定")
    }
}

struct PremiumDebugView: View {
    var body: some View {
        Text("プレミアム機能画面のテスト")
            .navigationTitle("プレミアム")
    }
}
// MARK: - Repository Test Functions
@MainActor
func testUserRepository() async {
    let userRepo = UserRepository()
    
    print("📊 Testing UserRepository:")
    print("   Current User: \(userRepo.getCurrentUser()?.email ?? "None")")
    print("   Total Users: \(userRepo.getTotalUserCount())")
    print("   Complete Profile Users: \(userRepo.getCompleteProfileUserCount())")
    print("   Active Users: \(userRepo.getActiveUsers().count)")
    
    // 新しいユーザー作成テスト
    do {
        let testUser = try await userRepo.createUser(email: "test-\(UUID().uuidString)@example.com", phoneNumber: "+819012345678")
        print("✅ Test user created: \(testUser.email)")
        
        // アクティビティ更新テスト
        try await userRepo.updateUserActivity(for: testUser)
        print("✅ User activity updated")
        
    } catch {
        print("❌ UserRepository test failed: \(error)")
    }
}

@MainActor
func testProfileRepository() async {
    let profileRepo = ProfileRepository()
    let userRepo = UserRepository()
    
    print("📊 Testing ProfileRepository:")
    
    guard let currentUser = userRepo.getCurrentUser() else {
        print("❌ No current user found for profile test")
        return
    }
    
    print("   Current Profile: \(profileRepo.getCurrentUserProfile()?.firstName ?? "None")")
    print("   Total Profiles: \(profileRepo.getTotalProfileCount())")
    print("   Complete Profiles: \(profileRepo.getCompleteProfileCount())")
    print("   Average Completion: \(String(format: "%.1f", profileRepo.getAverageProfileCompletionPercentage()))%")
    
    // Discovery profiles test
    let discoveryProfiles = profileRepo.getProfilesForDiscovery(excludingUserId: currentUser.id)
    print("   Discovery Profiles: \(discoveryProfiles.count)")
    
    // Search test
    let searchResults = profileRepo.searchProfiles(query: "太郎")
    print("   Search Results: \(searchResults.count)")
}

@MainActor
func testMediaRepository() async {
    let mediaRepo = MediaRepository()
    let profileRepo = ProfileRepository()
    
    print("📊 Testing MediaRepository:")
    print("   Total Media: \(mediaRepo.getTotalMediaCount())")
    print("   Photos: \(mediaRepo.getMediaCount(by: .photo))")
    print("   Videos: \(mediaRepo.getMediaCount(by: .video))")
    print("   Voice: \(mediaRepo.getMediaCount(by: .voice))")
    
    if let currentProfile = profileRepo.getCurrentUserProfile() {
        let stats = mediaRepo.getMediaStatistics(for: currentProfile.id)
        print("   Current Profile Media:")
        print("     Total: \(stats.totalCount)")
        print("     Photos: \(stats.photoCount)")
        print("     Videos: \(stats.videoCount)")
        print("     Voice: \(stats.voiceCount)")
        print("     Has Main Photo: \(stats.hasMainPhoto)")
        print("     Meets Requirements: \(stats.isMinimumRequirementMet)")
        
        // Test media creation
        do {
            let testMedia = try await mediaRepo.createMedia(type: .photo, url: "https://example.com/test.jpg", order: 99)
            print("✅ Test media created: \(testMedia.id)")
            
            // Test upload simulation
            let uploadedUrl = try await mediaRepo.uploadMedia(testMedia, localPath: "/tmp/test.jpg")
            print("✅ Media upload simulated: \(uploadedUrl)")
            
        } catch {
            print("❌ MediaRepository test failed: \(error)")
        }
    }
}
#endif

#Preview {
    TabBarView()
}