# Ender (Hinge Clone) - 最終ディレクトリ構成

## 設計方針

- **POC向けシンプル構成**
- **Repository層で HTTP通信も担当**（Network層なし）
- **Routing層なし**（SwiftUIの標準機能を使用）
- **必要最小限から開始、後で拡張**

## ディレクトリ構成

```
Ender/
├── Ender.xcodeproj/                    # Xcodeプロジェクト設定
├── Ender/                              # メインアプリターゲット
│   ├── App/                            # アプリケーション層（薄く）
│   │   ├── EnderApp.swift             # アプリエントリーポイント
│   │   └── AppConfiguration.swift      # アプリ設定（必要時）
│   │
│   ├── Core/                          # コア機能・共通レイヤー
│   │   ├── Data/                      # データレイヤー
│   │   │   ├── Models/                # SwiftData Models
│   │   │   │   ├── User.swift
│   │   │   │   ├── Profile.swift
│   │   │   │   ├── Match.swift
│   │   │   │   ├── Message.swift
│   │   │   │   ├── Photo.swift
│   │   │   │   └── Prompt.swift
│   │   │   ├── Repositories/          # データ管理・HTTP通信層
│   │   │   │   ├── UserRepository.swift      # ユーザー管理 + API通信
│   │   │   │   ├── ProfileRepository.swift   # プロフィール管理 + API通信
│   │   │   │   ├── MatchRepository.swift     # マッチング + API通信
│   │   │   │   ├── MessageRepository.swift   # メッセージ + API通信
│   │   │   │   └── MediaRepository.swift     # 写真・動画アップロード + API通信
│   │   │   └── DataManager.swift      # SwiftData設定
│   │   │
│   │   ├── Extensions/                # Swift拡張
│   │   │   ├── View+Extensions.swift
│   │   │   ├── Color+Extensions.swift
│   │   │   └── Date+Extensions.swift
│   │   │
│   │   └── Utilities/                 # ユーティリティ
│   │       ├── LocationManager.swift
│   │       ├── ImageProcessor.swift
│   │       ├── HTTPClient.swift       # 共通HTTP通信ヘルパー
│   │       └── Constants.swift
│   │
│   ├── Features/                      # 機能別モジュール（UI Flow順）
│   │   ├── Authentication/            # 認証（Login/Signup）
│   │   │   ├── Views/
│   │   │   │   ├── AuthenticationView.swift
│   │   │   │   ├── LoginView.swift
│   │   │   │   └── SignupView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── AuthenticationViewModel.swift
│   │   │   └── Services/
│   │   │       └── AuthenticationService.swift
│   │   │
│   │   ├── Onboarding/               # オンボーディング（22画面）
│   │   │   ├── Views/
│   │   │   │   ├── OnboardingContainerView.swift
│   │   │   │   ├── WelcomeView.swift
│   │   │   │   ├── PermissionView.swift
│   │   │   │   └── OnboardingSteps/
│   │   │   │       ├── Step1WelcomeView.swift
│   │   │   │       ├── Step2PhoneView.swift
│   │   │   │       └── ...
│   │   │   ├── ViewModels/
│   │   │   │   └── OnboardingViewModel.swift
│   │   │   └── Models/
│   │   │       └── OnboardingStep.swift
│   │   │
│   │   ├── ProfileCreation/          # プロフィール作成（28画面）
│   │   │   ├── Views/
│   │   │   │   ├── ProfileCreationContainerView.swift
│   │   │   │   ├── BasicInfoView.swift
│   │   │   │   ├── PhotoUploadView.swift
│   │   │   │   ├── PromptsView.swift
│   │   │   │   └── VoicePromptView.swift
│   │   │   ├── ViewModels/
│   │   │   │   ├── ProfileCreationViewModel.swift
│   │   │   │   └── PhotoUploadViewModel.swift
│   │   │   └── Components/
│   │   │       ├── PhotoUploadCard.swift
│   │   │       └── PromptCard.swift
│   │   │
│   │   ├── Personalization/          # パーソナライゼーション（33画面）
│   │   │   ├── Views/
│   │   │   │   ├── PersonalizationContainerView.swift
│   │   │   │   ├── PreferencesView.swift
│   │   │   │   ├── LifestyleView.swift
│   │   │   │   └── DealbreakersView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── PersonalizationViewModel.swift
│   │   │   └── Models/
│   │   │       └── UserPreferences.swift
│   │   │
│   │   ├── Feed/                     # メインフィード（18画面）
│   │   │   ├── Views/
│   │   │   │   ├── FeedView.swift
│   │   │   │   ├── ProfileCardView.swift
│   │   │   │   └── Components/
│   │   │   │       ├── ProfilePromptCard.swift
│   │   │   │       ├── PhotoCard.swift
│   │   │   │       └── ActionButtons.swift
│   │   │   ├── ViewModels/
│   │   │   │   ├── FeedViewModel.swift
│   │   │   │   └── ProfileCardViewModel.swift
│   │   │   └── Services/
│   │   │       └── MatchingService.swift
│   │   │
│   │   ├── ProfileDetail/            # プロフィール詳細（9画面）
│   │   │   ├── Views/
│   │   │   │   ├── ProfileDetailView.swift
│   │   │   │   ├── FullPhotoView.swift
│   │   │   │   └── ProfilePromptDetailView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── ProfileDetailViewModel.swift
│   │   │   └── Components/
│   │   │       └── InteractionButton.swift
│   │   │
│   │   ├── Messaging/                # メッセージング
│   │   │   ├── Views/
│   │   │   │   ├── ConversationListView.swift
│   │   │   │   ├── ChatView.swift
│   │   │   │   └── MessageBubble.swift
│   │   │   ├── ViewModels/
│   │   │   │   ├── ConversationViewModel.swift
│   │   │   │   └── ChatViewModel.swift
│   │   │   └── Services/
│   │   │       └── MessageService.swift
│   │   │
│   │   ├── Upload/                   # アップロード管理（14画面）
│   │   │   ├── Views/
│   │   │   │   ├── PhotoUploadView.swift
│   │   │   │   ├── PhotoEditView.swift
│   │   │   │   └── VideoUploadView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── UploadViewModel.swift
│   │   │   └── Services/
│   │   │       └── MediaUploadService.swift
│   │   │
│   │   ├── Premium/                  # プレミアム機能（10画面）
│   │   │   ├── Views/
│   │   │   │   ├── UpgradeView.swift
│   │   │   │   ├── SubscriptionView.swift
│   │   │   │   └── PremiumFeaturesView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── PremiumViewModel.swift
│   │   │   └── Services/
│   │   │       └── SubscriptionService.swift
│   │   │
│   │   ├── Settings/                 # 設定・管理
│   │   │   ├── Views/
│   │   │   │   ├── SettingsView.swift
│   │   │   │   ├── ProfileEditView.swift
│   │   │   │   ├── NotificationSettingsView.swift
│   │   │   │   └── ReportIssueView.swift
│   │   │   ├── ViewModels/
│   │   │   │   └── SettingsViewModel.swift
│   │   │   └── Services/
│   │   │       └── SettingsService.swift
│   │   │
│   │   └── Shared/                   # 共通UI要素
│   │       ├── Views/
│   │       │   ├── TabBarView.swift
│   │       │   ├── NavigationView.swift
│   │       │   └── LoadingView.swift
│   │       ├── Components/
│   │       │   ├── CustomButton.swift
│   │       │   ├── CustomTextField.swift
│   │       │   ├── PhotoPicker.swift
│   │       │   └── RatingSystem.swift
│   │       └── Modifiers/
│   │           ├── CardModifier.swift
│   │           └── ShimmerModifier.swift
│   │
│   ├── Assets.xcassets/              # アプリリソース（既存）
│   │   ├── Create/                   # 既存のHinge UI参考資料
│   │   ├── Delete/
│   │   ├── Details/
│   │   ├── FEed/
│   │   ├── Notification/
│   │   ├── Onboarding/
│   │   ├── Personalization/
│   │   ├── ReportIssue/
│   │   ├── Upgrade/
│   │   ├── Upload/
│   │   ├── AppIcon.appiconset/        # アプリアイコン
│   │   ├── Colors/                   # カラーパレット
│   │   └── Images/                   # 共通画像
│   │
│   ├── Docs/                         # ドキュメント（既存）
│   │   ├── ui-flow-diagram.md
│   │   ├── ui-flow-diagram-ja.md
│   │   └── final-directory-structure.md
│   │
│   ├── Preview Content/              # SwiftUIプレビュー
│   │   └── Preview Assets.xcassets/
│   │
│   └── Info.plist                    # アプリ情報
│
├── EnderTests/                       # ユニットテスト
│   ├── CoreTests/
│   │   ├── DataTests/
│   │   └── RepositoryTests/
│   ├── FeaturesTests/
│   │   ├── AuthenticationTests/
│   │   ├── OnboardingTests/
│   │   └── FeedTests/
│   └── MockData/
│       └── MockUsers.swift
│
├── EnderUITests/                     # UIテスト
│   ├── AuthenticationUITests.swift
│   ├── OnboardingUITests.swift
│   ├── FeedUITests.swift
│   └── ProfileCreationUITests.swift
│
└── Screenshots/                      # 参考スクリーンショット（既存）
    ├── create/
    ├── delete/
    ├── details/
    ├── feed/
    ├── notification/
    ├── onboarding/
    ├── personalization/
    ├── report issue/
    ├── upgrade/
    └── upload/
```

## Repository層での HTTP通信実装例

```swift
// Core/Data/Repositories/UserRepository.swift
import Foundation
import SwiftData

@MainActor
class UserRepository: ObservableObject {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    // ローカルデータ取得
    func getCurrentUser() -> User? {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { $0.isCurrentUser == true }
        )
        return try? modelContext.fetch(descriptor).first
    }
    
    // API通信 + ローカル保存
    func loginUser(email: String, password: String) async throws -> User {
        // 1. HTTP POST
        let url = URL(string: "https://api.example.com/auth/login")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let loginData = ["email": email, "password": password]
        request.httpBody = try JSONSerialization.data(withJSONObject: loginData)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // 2. レスポンス処理
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AuthError.loginFailed
        }
        
        let userResponse = try JSONDecoder().decode(UserResponse.self, from: data)
        
        // 3. SwiftDataに保存
        let user = User(from: userResponse)
        modelContext.insert(user)
        try modelContext.save()
        
        return user
    }
}
```

## ナビゲーション実装例（Routing層なし）

```swift
// Features/Onboarding/ViewModels/OnboardingViewModel.swift
@MainActor
class OnboardingViewModel: ObservableObject {
    @Published var currentStep = 1
    @Published var showProfileCreation = false
    @Published var isCompleted = false
    
    func nextStep() {
        if currentStep < 22 {
            currentStep += 1
        } else {
            completeOnboarding()
        }
    }
    
    private func completeOnboarding() {
        isCompleted = true
        showProfileCreation = true
    }
}

// Features/Onboarding/Views/OnboardingContainerView.swift
struct OnboardingContainerView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        NavigationStack {
            // オンボーディング画面
            OnboardingStepView(step: viewModel.currentStep)
                .navigationDestination(isPresented: $viewModel.showProfileCreation) {
                    ProfileCreationContainerView()
                }
        }
    }
}
```

## 実装優先度

### Phase 1: 基盤構築（1-2週間）
1. **Core/Data/Models**: 基本データモデル（User, Profile）
2. **Core/Data/DataManager**: SwiftData設定
3. **Core/Data/Repositories**: UserRepository, ProfileRepository（ローカルのみ）
4. **Features/Shared**: TabBarView, 基本UI要素

### Phase 2: 認証・オンボーディング（1-2週間）
1. **Features/Authentication**: ログイン・サインアップ（ローカル認証）
2. **Features/Onboarding**: オンボーディングフロー（基本的な画面遷移）
3. **Repository層にHTTP通信追加**

### Phase 3: コア機能（2-3週間）
1. **Features/ProfileCreation**: プロフィール作成
2. **Features/Feed**: メイン発見機能
3. **Features/ProfileDetail**: プロフィール詳細

### Phase 4: 拡張機能（必要に応じて）
1. **Features/Messaging**: メッセージング
2. **Features/Premium**: プレミアム機能
3. **テスト拡充・UI改善**

## 技術スタック

- **UI**: SwiftUI + NavigationStack
- **データ**: SwiftData (iOS 17+)
- **HTTP通信**: URLSession
- **認証**: 独自認証 → 後でSign in with Apple追加
- **写真**: PhotosUI
- **位置情報**: CoreLocation（必要時）
- **テスト**: Swift Testing

この構成により、**シンプルで拡張可能なHingeクローンPOC**の開発が効率的に進められます。