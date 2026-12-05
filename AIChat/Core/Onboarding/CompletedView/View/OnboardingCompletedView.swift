//
//  OnboardingCompletedView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

struct OnboardingCompletedView: View {
    @State var presenter: OnboardingCompletedPresenter

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Setup Completed! 🎉")
                .accessibilityIdentifier(AccessibilityID.Onboarding.completed)
                .accessibilityValue(presenter.selectedColorHex)
                .font(.largeTitle)
                .fontWeight(.semibold)
                .foregroundStyle(presenter.selectedColor)

            Text("We've set up your profile and you're ready to start chatting")
                .font(.title)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
        .frame(maxHeight: .infinity)
        .screenAppearAnalytics(viewName: "OnboardingCompletedView")
        .safeAreaInset(edge: .bottom) {
            AsyncCallToActionButton(title: "Finish", buttonColor: presenter.selectedColor, conditionToLoad: .constant(presenter.isLoadingToSetupProfile)) {
                presenter.onFinishButtonPressed()
            }
            .accessibilityIdentifier(AccessibilityID.Onboarding.finish)
        }
        .padding(16)
    }
}

#Preview {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    container.register(UserManager.self, service: UserManager(services: MockUserServicesContainer(user: .mock)))
    let builder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        builder.onboardingCompletedView(router: router, selectedColor: .red, defaultCharacter: "Man")
    }
    .previewEnvironment()
    .environment(logManager)
}
