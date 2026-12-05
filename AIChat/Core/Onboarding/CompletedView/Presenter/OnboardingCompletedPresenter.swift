//
//  OnboardingCompletedPresenter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

@MainActor
@Observable
class OnboardingCompletedPresenter {
    private let interactor: OnboardingCompletedInteractor
    private let router: OnboardingCompletedRouter
    let selectedColor: Color
    let selectedDefaultCharacter: String?

    private(set) var isLoadingToSetupProfile = false

    var selectedColorHex: String {
        selectedColor.toHex()
    }

    init(
        interactor: OnboardingCompletedInteractor,
        router: OnboardingCompletedRouter,
        selectedColor: Color = .accentColor,
        selectedDefaultCharacter: String? = nil
    ) {
        self.interactor = interactor
        self.router = router
        self.selectedColor = selectedColor
        self.selectedDefaultCharacter = selectedDefaultCharacter
    }

    func onFinishButtonPressed() {
        guard !isLoadingToSetupProfile else { return }
        let hex = selectedColorHex
        interactor.trackEvent(event: OnboardingCompletedViewEvent.finishStart(colorHex: hex))
        isLoadingToSetupProfile = true

        Task {
            defer { isLoadingToSetupProfile = false }
            do {
                try await interactor.markOnboardingAsCompleted(profileColorHex: hex, defaultCharacter: selectedDefaultCharacter)
                interactor.trackEvent(event: OnboardingCompletedViewEvent.finishSuccess(colorHex: hex))
                interactor.updateAppState(showTabBar: true)
            } catch {
                interactor.trackEvent(event: OnboardingCompletedViewEvent.finishFail(error: error))
                router.showAlert(alert: AnyAppAlert(error: error))
            }
        }
    }
}

extension OnboardingCompletedPresenter {
    enum OnboardingCompletedViewEvent: LoggableEvent {
        case finishStart(colorHex: String)
        case finishSuccess(colorHex: String)
        case finishFail(error: Error)

        var eventName: String {
            switch self {
            case .finishStart:
                return "OnboardingCompletedView_Finish_Start"
            case .finishSuccess:
                return "OnboardingCompletedView_Finish_Success"
            case .finishFail:
                return "OnboardingCompletedView_Finish_Fail"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case .finishStart(colorHex: let hex),
                 .finishSuccess(colorHex: let hex):
                return hex.asEventParameter(key: "profile_color_hex")
            case .finishFail(error: let error):
                return error.asEventParameter
            }
        }

        var type: LogType {
            switch self {
            case .finishFail:
                return .severe
            default:
                return .analytic
            }
        }
    }
}
