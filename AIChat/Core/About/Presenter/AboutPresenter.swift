//
//  AboutPresenter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
@Observable
class AboutPresenter {
    private let interactor: AboutInteractor
    private let router: AboutRouter

    init(interactor: AboutInteractor, router: AboutRouter) {
        self.interactor = interactor
        self.router = router
    }

    func onDismissPressed() {
        interactor.trackEvent(event: AboutViewEvent.userDidTapClose)
        router.dismissScreen()
    }
}

extension AboutPresenter {
    enum AboutViewEvent: LoggableEvent {
        case userDidTapClose

        var eventName: String {
            switch self {
            case .userDidTapClose:
                "AboutView_UserDidTapClose"
            }
        }

        var parameters: [String: Any]? {
            nil
        }

        var type: LogType {
            .analytic
        }
    }
}
