//
//  ContentView.swift
//  Ender
//
//  Created by 0xwata . on 2025/09/19.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabBarView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
