import SwiftUI

struct BottomBar: View {
    @Binding var selectedTab: TabItem
    
    var body: some View {
        HStack {
            ForEach(TabItem.allCases, id: \.self) { tab in
                TabBarButton(
                    tab: tab,
                    isSelected: selectedTab == tab,
                    action: { selectedTab = tab }
                )
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .background(
            Rectangle()
                .fill(.background)
                .shadow(
                    color: Color.black.opacity(0.1),
                    radius: 8,
                    x: 0,
                    y: -2
                )
        )
    }
}

struct TabBarButton: View {
    let tab: TabItem
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tab.iconName)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(isSelected ? .pink : .secondary)
                
                Text(tab.title)
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .pink : .secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

enum TabItem: String, CaseIterable {
    case discover = "discover"
    case likes = "likes"
    case messages = "messages"
    case profile = "profile"
    #if DEBUG
    case debug = "debug"
    #endif
    
    var title: String {
        switch self {
        case .discover:
            return "発見"
        case .likes:
            return "いいね"
        case .messages:
            return "メッセージ"
        case .profile:
            return "プロフィール"
        #if DEBUG
        case .debug:
            return "開発"
        #endif
        }
    }
    
    var iconName: String {
        switch self {
        case .discover:
            return "heart.circle"
        case .likes:
            return "heart.fill"
        case .messages:
            return "message.circle"
        case .profile:
            return "person.circle"
        #if DEBUG
        case .debug:
            return "hammer.circle"
        #endif
        }
    }
}

#Preview {
    VStack {
        Spacer()
        
        BottomBar(selectedTab: .constant(.discover))
    }
    .background(Color.gray.opacity(0.1))
}