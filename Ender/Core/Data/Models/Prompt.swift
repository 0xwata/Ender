import Foundation
import SwiftData

@Model  
final class Prompt {
    @Attribute(.unique) var id: String
    var question: String
    var textAnswer: String?
    var order: Int
    var createdAt: Date
    var updatedAt: Date
    
    // Relationships
    @Relationship(deleteRule: .nullify, inverse: \Profile.prompts) var profile: Profile?
    
    // TODO: Mediaとの循環参照を避けるため一時的にコメントアウト
    // @Relationship(deleteRule: .cascade) var voiceMedia: Media? // voice type only
    
    init(id: String = UUID().uuidString, question: String, order: Int) {
        self.id = id
        self.question = question
        self.order = order
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // MARK: - Convenience Initializers
    
    /// 事前定義された質問から作成
    static func fromPredefined(_ predefinedPrompt: PredefinedPrompt, order: Int) -> Prompt {
        return Prompt(question: predefinedPrompt.question, order: order)
    }
    
    // MARK: - Computed Properties
    
    /// テキスト回答があるか
    var hasTextAnswer: Bool { 
        textAnswer != nil && !textAnswer!.isEmpty 
    }
    
    /// 音声回答があるか（TODO: 後で実装）
    var hasVoiceAnswer: Bool { 
        // voiceMedia != nil
        false // 一時的にfalse
    }
    
    /// 何らかの回答があるか
    var isAnswered: Bool { 
        hasTextAnswer || hasVoiceAnswer 
    }
    
    /// 音声回答の長さ（TODO: 後で実装）
    var voiceDuration: TimeInterval? {
        // voiceMedia?.duration
        nil // 一時的にnil
    }
    
    /// 音声回答の表示用時間（TODO: 後で実装）
    var formattedVoiceDuration: String? {
        // voiceMedia?.formattedDuration
        nil // 一時的にnil
    }
    
    /// 回答のタイプ
    var answerType: PromptAnswerType {
        if hasTextAnswer && hasVoiceAnswer {
            return .both
        } else if hasVoiceAnswer {
            return .voice
        } else if hasTextAnswer {
            return .text
        } else {
            return .none
        }
    }
    
    // MARK: - Methods
    
    /// テキスト回答を設定
    func setTextAnswer(_ answer: String) {
        textAnswer = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedAt = Date()
        
        // プロフィールの完成度を再計算
        profile?.calculateCompletionPercentage()
    }
    
    /// 音声回答を設定（TODO: 後で実装）
    func setVoiceAnswer(_ media: Media) {
        guard media.type == .voice else { return }
        // voiceMedia = media
        updatedAt = Date()
        
        // プロフィールの完成度を再計算
        profile?.calculateCompletionPercentage()
    }
    
    /// 回答をクリア
    func clearAnswers() {
        textAnswer = nil
        // voiceMedia = nil  // TODO: 後で実装
        updatedAt = Date()
        
        // プロフィールの完成度を再計算
        profile?.calculateCompletionPercentage()
    }
    
    /// テキスト回答をクリア
    func clearTextAnswer() {
        textAnswer = nil
        updatedAt = Date()
        profile?.calculateCompletionPercentage()
    }
    
    /// 音声回答をクリア（TODO: 後で実装）
    func clearVoiceAnswer() {
        // voiceMedia = nil
        updatedAt = Date()
        profile?.calculateCompletionPercentage()
    }
}

// MARK: - Enums

enum PromptAnswerType {
    case none
    case text
    case voice
    case both
    
    var displayName: String {
        switch self {
        case .none: return "未回答"
        case .text: return "テキスト"
        case .voice: return "音声"
        case .both: return "テキスト・音声"
        }
    }
}

// MARK: - Predefined Prompts

struct PredefinedPrompt {
    let id: String
    let question: String
    let category: PromptCategory
    let isPopular: Bool
    
    static let all: [PredefinedPrompt] = [
        // パーソナリティ
        PredefinedPrompt(id: "life_goal", question: "私の人生の目標", category: .personality, isPopular: true),
        PredefinedPrompt(id: "random_fact", question: "私の好きな雑学", category: .personality, isPopular: true),
        PredefinedPrompt(id: "simple_pleasure", question: "私の小さな幸せ", category: .personality, isPopular: true),
        PredefinedPrompt(id: "mantra", question: "私のモットー", category: .personality, isPopular: false),
        
        // ライフスタイル
        PredefinedPrompt(id: "perfect_sunday", question: "理想的な日曜日の過ごし方", category: .lifestyle, isPopular: true),
        PredefinedPrompt(id: "travel_destination", question: "次に行きたい旅行先", category: .lifestyle, isPopular: true),
        PredefinedPrompt(id: "cooking_skill", question: "得意料理", category: .lifestyle, isPopular: false),
        PredefinedPrompt(id: "hobby", question: "最近ハマっていること", category: .lifestyle, isPopular: true),
        
        // 価値観
        PredefinedPrompt(id: "dealbreaker", question: "絶対に譲れないこと", category: .values, isPopular: false),
        PredefinedPrompt(id: "green_flag", question: "こんな人に惹かれます", category: .values, isPopular: true),
        PredefinedPrompt(id: "love_language", question: "愛情表現の仕方", category: .values, isPopular: false),
        
        // 趣味・興味
        PredefinedPrompt(id: "favorite_movie", question: "好きな映画・ドラマ", category: .interests, isPopular: true),
        PredefinedPrompt(id: "music_taste", question: "よく聞く音楽", category: .interests, isPopular: true),
        PredefinedPrompt(id: "book_recommendation", question: "おすすめの本", category: .interests, isPopular: false),
        PredefinedPrompt(id: "sports_activity", question: "好きなスポーツ・運動", category: .interests, isPopular: false),
    ]
    
    static var popular: [PredefinedPrompt] {
        all.filter { $0.isPopular }
    }
}

enum PromptCategory: String, CaseIterable {
    case personality = "personality"
    case lifestyle = "lifestyle" 
    case values = "values"
    case interests = "interests"
    
    var displayName: String {
        switch self {
        case .personality: return "パーソナリティ"
        case .lifestyle: return "ライフスタイル"
        case .values: return "価値観"
        case .interests: return "趣味・興味"
        }
    }
}