//
//  OnboardingAvatarTypeRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 05/12/2026.
//

import Foundation
import SwiftUI

@MainActor
protocol OnboardingAvatarTypeRouter {
    func showOnboardingCompletedView(selectedColor: Color, defaultCharacter: String?)
}
extension OnboardingRouter: OnboardingAvatarTypeRouter { }
