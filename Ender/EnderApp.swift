//
//  EnderApp.swift
//  Ender
//
//  Created by 0xwata . on 2025/09/19.
//

import SwiftUI
import SwiftData

@main
struct EnderApp: App {
    @State private var dataManager = DataManager.shared
    @State private var isDataManagerReady = false
    
    var body: some Scene {
        WindowGroup {
            Group {
                if isDataManagerReady {
                    ContentView()
                } else {
                    LoadingView()
                }
            }
            .task {
                await setupDataManager()
            }
        }
        .modelContainer(dataManager.modelContainer ?? createFallbackContainer())
    }
    
    @MainActor
    private func setupDataManager() async {
        print("🚀 Starting DataManager setup...")
        
        do {
            try dataManager.setup()
            print("✅ DataManager setup completed")
            
            #if DEBUG
            // 開発環境でのみダミーデータを作成
            do {
                try dataManager.createDummyData()
                print("✅ Dummy data creation completed")
            } catch {
                print("⚠️ Dummy data creation failed (non-critical): \(error)")
            }
            #endif
            
            isDataManagerReady = true
            
        } catch {
            print("❌ DataManager setup failed: \(error)")
            print("❌ Error type: \(type(of: error))")
            print("❌ Error details: \(error.localizedDescription)")
            
            if let dataError = error as? DataManagerError {
                print("❌ DataManagerError: \(dataError)")
            }
            
            // フォールバックで継続
            print("⚠️ Continuing with fallback container...")
            isDataManagerReady = true
        }
    }
    
    // フォールバック用の簡単なModelContainer
    private func createFallbackContainer() -> ModelContainer {
        let schema = Schema([Item.self]) // 最低限のスキーマ
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create fallback ModelContainer: \(error)")
        }
    }
}

// 簡単なローディング画面
struct LoadingView: View {
    var body: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
            Text("データベースを初期化中...")
                .padding(.top)
        }
    }
}
