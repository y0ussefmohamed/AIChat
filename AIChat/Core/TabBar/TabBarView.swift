//
//  TabBarView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

struct TabBarScreen: Identifiable {
    var id: AppTap { tag }

    let tag: AppTap
    let labelTitle: String
    let labelSystemImage: String
    var screenView: (Binding<AppTap>) -> AnyView
}

struct TabBarView: View {
    @Environment(LogManager.self) private var logManager
    @State private var selectedTab: AppTap = .explore
    var tabs: [TabBarScreen]

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(tabs) { tab in
                tab.screenView($selectedTab)
                    .tabItem {
                        Label(tab.labelTitle, systemImage: tab.labelSystemImage)
                    }
                    .tag(tab.tag)
            }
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
}
