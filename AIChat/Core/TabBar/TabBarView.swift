//
//  TabBarView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

struct TabBarView: View {
    @Environment(CoreBuilder.self) private var coreBuilder
    @Environment(LogManager.self) private var logManager

    @State private var selectedTab: AppTap = .explore

    var body: some View {
        TabView(selection: $selectedTab) {
            coreBuilder.exploreView()
                .tabItem {
                    Label("Explore", systemImage: "eyes")
                }
                .tag(AppTap.explore)

            coreBuilder.userChatsView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Chats", systemImage: "message")
                }
                .tag(AppTap.chats)

            coreBuilder.profileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(AppTap.profile)
        }
        .screenAppearAnalytics(viewName: "TabBarView")
        .onChange(of: selectedTab) { _, newTab in
            logManager.trackEvent(event: TabBarViewEvent.tabSelected(tab: newTab))
        }
    }
}

extension TabBarView {
    enum TabBarViewEvent: LoggableEvent {
        case tabSelected(tab: AppTap)

        var eventName: String {
            switch self {
            case .tabSelected:
                return "TabBarView_Tab_Selected"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case .tabSelected(tab: let tab):
                return tab.asEventParameter
            }
        }

        var type: LogType {
            .analytic
        }
    }
}

#Preview {
    let coreBuilder = DevPreview.shared.coreBuilder
    return coreBuilder.tabBarView()
        .previewEnvironment()
        .environment(coreBuilder)
}
