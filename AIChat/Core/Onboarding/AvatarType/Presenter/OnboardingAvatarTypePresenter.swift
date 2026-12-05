//
//  OnboardingAvatarTypePresenter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 05/12/2026.
//

import Foundation
import SwiftUI

@MainActor
protocol OnboardingAvatarTypeInteractor {
    func trackEvent(event: any LoggableEvent)
}
extension OnboardingInteractor: OnboardingAvatarTypeInteractor {}

@MainActor
@Observable
class OnboardingAvatarTypePresenter {
    private let interactor: OnboardingAvatarTypeInteractor
    private let router: OnboardingAvatarTypeRouter
    private let selectedColor: Color

    var selectedCharacter: CharacterOption = .default

    init(interactor: OnboardingAvatarTypeInteractor, router: OnboardingAvatarTypeRouter, selectedColor: Color) {
        self.interactor = interactor
        self.router = router
        self.selectedColor = selectedColor
    }

    func onContinuePressed() {
        interactor.trackEvent(event: OnboardingAvatarTypeViewEvent.continueButtonPressed(
            colorHex: selectedColor.toHex(),
            defaultCharacter: selectedCharacter.rawValue
        ))
        router.showOnboardingCompletedView(selectedColor: selectedColor, defaultCharacter: selectedCharacter.rawValue)
    }
}

extension OnboardingAvatarTypePresenter {
    enum OnboardingAvatarTypeViewEvent: LoggableEvent {
        case continueButtonPressed(colorHex: String, defaultCharacter: String)

        var eventName: String {
            switch self {
            case .continueButtonPressed:
                return "OnboardingAvatarTypeView_Continue_Pressed"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case let .continueButtonPressed(colorHex, defaultCharacter):
                return [
                    "profile_color_hex": colorHex,
                    "default_character_option": defaultCharacter
                ]
            }
        }

        var type: LogType {
            .analytic
        }
    }
}
