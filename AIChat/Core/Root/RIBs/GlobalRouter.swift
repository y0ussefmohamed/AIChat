//
//  GlobalRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting

struct GlobalRouterView<Content: View>: View {
    let content: (any Router) -> Content

    init(@ViewBuilder content: @escaping (any Router) -> Content) {
        self.content = content
    }

    var body: some View {
        RouterView { router in
            content(router)
        }
    }
}

@MainActor
protocol GlobalRouter {
    var router: Router { get }
}

/// methods shared by all Routers
extension GlobalRouter {

    // MARK: Segues

    func dismissScreen() {
        router.dismissScreen()
    }

    // MARK: Modals

    func dismissModal() {
        router.dismissModal()
    }

    // MARK: Alerts

    func showAlert(alert: AnyAppAlert) {
        router.showAlert(.alert, title: alert.title, subtitle: alert.subtitle, buttons: alert.buttons)
    }

    func showDialog(dialog: AnyAppAlert) {
        router.showAlert(.confirmationDialog, title: dialog.title, subtitle: dialog.subtitle, buttons: dialog.buttons)
    }

    func dismissAlert() {
        router.dismissAlert()
    }
}
