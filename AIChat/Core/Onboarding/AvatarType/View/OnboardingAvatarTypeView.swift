//
//  OnboardingAvatarTypeView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 05/12/2026.
//

import SwiftUI

struct OnboardingAvatarTypeView: View {
    @State var presenter: OnboardingAvatarTypePresenter

    var body: some View {
        VStack(spacing: 24) {
            Text("Which avatar do you want to chat with first?")
                .multilineTextAlignment(.center)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 24)

            Picker("", selection: $presenter.selectedCharacter) {
                ForEach(CharacterOption.allCases, id: \.self) { option in
                    Text(option.rawValue.capitalized)
                        .tag(option)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(maxHeight: .infinity, alignment: .top)

            Text("Continue")
                .callToActionButton()
                .styledButton(.pressable) {
                    presenter.onContinuePressed()
                }
        }
        .screenAppearAnalytics(viewName: "OnboardingAvatarTypeView")
        .padding(24)
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    let container = DevPreview.shared.container
    let builder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        builder.onboardingAvatarTypeView(router: router, selectedColor: .red)
    }
    .previewEnvironment()
}
